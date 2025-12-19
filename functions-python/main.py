"""Egopedia Cloud Functions - Python implementation."""
import base64
import json
from firebase_functions import https_fn, options
from firebase_admin import initialize_app, firestore, storage
from google import genai
from google.genai.types import GenerateContentConfig

# Initialize Firebase Admin
initialize_app()

# Configuration
GCP_PROJECT = "egopedia-36a57"
VERTEX_AI_LOCATION = "europe-west1"
MODEL_NAME = "gemini-2.0-flash-001"  # gemini-1.5-pro not available, use 2.0-flash

# Initialize Gemini client
genai_client = genai.Client(
    vertexai=True,
    project=GCP_PROJECT,
    location=VERTEX_AI_LOCATION,
)


def get_firestore():
    """Get Firestore client."""
    return firestore.client()


def get_storage_bucket():
    """Get Storage bucket."""
    return storage.bucket()


# System prompts for agents
STRUCTURE_PROMPT = """You are an expert course creator. Create a course structure (outline only, no content yet).

Output valid JSON with this exact format:
{
  "title": "Course Title",
  "modules": [
    {
      "title": "Module 1 Title",
      "overview": "Brief 1-2 sentence description of what this module covers"
    }
  ]
}

Rules:
- Create exactly the number of modules requested
- Each module title should be clear and descriptive
- Overview should hint at key topics without full content
- NO content field - just title and overview
- Output JSON only, no markdown code blocks"""

MODULE_CONTENT_PROMPT = """You are an expert educator. Write the full educational content for a single module.

Output ONLY the module content in markdown format. Do NOT wrap in JSON or code blocks.

Content requirements:
- Start with a brief overview paragraph
- Use ### headings for sections within the module
- Include rich explanations with examples
- Use bullet points, bold text, code blocks where appropriate
- Content length should match the duration:
  * 10 min = ~1000 words
  * 15 min = ~1500 words
  * 20 min = ~2000 words
  * 30 min = ~3000 words
- Always refer to this as a "module", never "session"
- End with a "Key Takeaways" section

Output plain markdown text only."""

QUESTIONS_PROMPT = """You are an expert educator. Create quiz questions for a module.

Output valid JSON array of questions:
[
  {
    "text": "Question text here?",
    "options": ["Option A", "Option B", "Option C", "Option D"],
    "correctIndex": 0
  }
]

Rules:
- Create the exact number of questions requested
- Each question has exactly 4 options
- correctIndex is 0-3 indicating the correct answer
- Questions should test understanding of the module content
- Mix conceptual, application, and recall questions
- Output JSON array only, no markdown code blocks"""

EXAM_PROMPT = """You are an expert educator. Create a final exam covering all modules.

Output valid JSON array of questions:
[
  {
    "text": "Question text here?",
    "options": ["Option A", "Option B", "Option C", "Option D"],
    "correctIndex": 0
  }
]

Rules:
- Create 10-15 comprehensive questions
- Cover material from ALL modules
- correctIndex is 0-3 indicating the correct answer
- Include a mix of difficulty levels
- Output JSON array only, no markdown code blocks"""


LEVEL_DESCRIPTIONS = {
    1: "Beginner - assume no prior knowledge",
    2: "Elementary - basic understanding exists",
    3: "Intermediate - comfortable with fundamentals",
    4: "Advanced - ready for complex concepts",
}


def extract_json(text: str) -> str:
    """Extract JSON from text, handling markdown code blocks."""
    import re
    if "```" in text:
        json_match = re.search(r"```(?:json)?\s*([\s\S]*?)```", text)
        if json_match:
            return json_match.group(1).strip()
    return text.strip()


def generate_course_structure(topic: str, level: int, number_of_modules: int) -> dict:
    """Step 1: Generate course structure (titles and overviews only)."""
    user_message = f"""Create a course structure for:

Topic: {topic}
Level: {LEVEL_DESCRIPTIONS.get(level, "Intermediate")}
Number of Modules: exactly {number_of_modules} modules

Output the structure as JSON."""

    response = genai_client.models.generate_content(
        model=MODEL_NAME,
        contents=user_message,
        config=GenerateContentConfig(
            system_instruction=STRUCTURE_PROMPT,
            temperature=0.7,
            max_output_tokens=2048,
        ),
    )

    return json.loads(extract_json(response.text))


def generate_module_content(
    topic: str,
    level: int,
    module_title: str,
    module_overview: str,
    module_duration: int,
) -> str:
    """Step 2: Generate content for a single module (plain markdown)."""
    user_message = f"""Write the educational content for this module:

Course Topic: {topic}
Level: {LEVEL_DESCRIPTIONS.get(level, "Intermediate")}
Module Title: {module_title}
Module Overview: {module_overview}
Target Duration: {module_duration} minutes (approximately {module_duration * 100} words)

Write comprehensive educational content in markdown format."""

    response = genai_client.models.generate_content(
        model=MODEL_NAME,
        contents=user_message,
        config=GenerateContentConfig(
            system_instruction=MODULE_CONTENT_PROMPT,
            temperature=0.7,
            max_output_tokens=8192,
        ),
    )

    # Return plain markdown, strip any accidental code blocks
    text = response.text.strip()
    if text.startswith("```markdown"):
        text = text[11:]
    if text.startswith("```"):
        text = text[3:]
    if text.endswith("```"):
        text = text[:-3]
    return text.strip()


def generate_module_questions(
    module_title: str,
    module_content: str,
    num_questions: int,
) -> list:
    """Step 3: Generate questions for a module."""
    user_message = f"""Create {num_questions} quiz questions for this module:

Module Title: {module_title}

Module Content:
{module_content[:4000]}  # Truncate to avoid token limits

Create exactly {num_questions} multiple choice questions."""

    response = genai_client.models.generate_content(
        model=MODEL_NAME,
        contents=user_message,
        config=GenerateContentConfig(
            system_instruction=QUESTIONS_PROMPT,
            temperature=0.5,
            max_output_tokens=4096,
        ),
    )

    questions = json.loads(extract_json(response.text))
    # Convert correctIndex to correctIndices for compatibility
    for q in questions:
        if "correctIndex" in q:
            q["correctIndices"] = [q.pop("correctIndex")]
    return questions


def generate_exam_questions(course_title: str, modules_summary: str) -> list:
    """Step 4: Generate final exam questions."""
    user_message = f"""Create a final exam for this course:

Course: {course_title}

Modules covered:
{modules_summary}

Create 10-15 comprehensive exam questions."""

    response = genai_client.models.generate_content(
        model=MODEL_NAME,
        contents=user_message,
        config=GenerateContentConfig(
            system_instruction=EXAM_PROMPT,
            temperature=0.5,
            max_output_tokens=4096,
        ),
    )

    questions = json.loads(extract_json(response.text))
    # Convert correctIndex to correctIndices for compatibility
    for q in questions:
        if "correctIndex" in q:
            q["correctIndices"] = [q.pop("correctIndex")]
    return questions

def build_course_markdown(
    title: str,
    modules: list,  # Each module has: title, content, questions
    exam_questions: list,
) -> str:
    """Build final markdown from generated content.

    Output format matches CourseContentParser expectations:
    - # = Course title (level 1, one per file)
    - ## = Module titles (level 2)
    - ### = Internal section headings (level 3)
    - ### Questions = validation questions section
    - ## Exam = final exam section
    """
    lines = []

    # Course title at level 1
    lines.append(f"# {title}")
    lines.append("")

    # Add modules
    for i, module in enumerate(modules, 1):
        lines.append(f"## Module {i}: {module['title']}")
        lines.append("")

        # Module content
        if module.get("content"):
            lines.append("### Content")
            lines.append("")
            lines.append(module["content"])
            lines.append("")

        # Questions
        if module.get("questions"):
            lines.append("### Questions")
            lines.append("")

            for j, q in enumerate(module["questions"], 1):
                lines.append(f"{j}. {q['text']}")

                for k, option in enumerate(q.get("options", [])):
                    is_correct = k in q.get("correctIndices", [])
                    marker = "[x]" if is_correct else "[ ]"
                    lines.append(f"   - {marker} {option}")
                lines.append("")

    # Add exam
    if exam_questions:
        lines.append("## Exam")
        lines.append("")

        for i, q in enumerate(exam_questions, 1):
            lines.append(f"{i}. {q['text']}")

            for j, option in enumerate(q.get("options", [])):
                is_correct = j in q.get("correctIndices", [])
                marker = "[x]" if is_correct else "[ ]"
                lines.append(f"   - {marker} {option}")
            lines.append("")

    return "\n".join(lines)


@https_fn.on_call(
    region="europe-west1",
    memory=options.MemoryOption.GB_1,
    timeout_sec=540,
)
def generateCourse(req: https_fn.CallableRequest) -> dict:
    """Generate a new course using AI agents.

    Args:
        req: Firebase callable request with data containing:
            - topic: Course topic
            - level: Difficulty level (1-4)
            - sessionDurationMinutes: Duration per session

    Returns:
        dict with courseId and status
    """
    # Verify authentication
    if not req.auth:
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.UNAUTHENTICATED,
            message="Must be logged in",
        )

    user_id = req.auth.uid
    data = req.data

    # Validate input
    topic = data.get("topic")
    if not topic or not isinstance(topic, str):
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
            message="Topic is required",
        )

    if len(topic) < 10 or len(topic) > 500:
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
            message="Topic must be between 10 and 500 characters",
        )

    level = data.get("level")
    if not level or level not in [1, 2, 3, 4]:
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
            message="Level must be 1, 2, 3, or 4",
        )

    session_duration = data.get("sessionDurationMinutes")
    if not session_duration or session_duration < 10 or session_duration > 60:
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
            message="Module duration must be between 10 and 60 minutes",
        )

    number_of_modules = data.get("numberOfModules", 5)
    if number_of_modules < 3 or number_of_modules > 10:
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
            message="Number of modules must be between 3 and 10",
        )

    # Create initial course document
    db = get_firestore()
    course_ref = db.collection("courses").document()
    course_id = course_ref.id
    content_path = f"courses/{course_id}/content.md"

    from datetime import datetime

    now = datetime.utcnow()

    initial_course = {
        "creatorId": user_id,
        "title": f"Learning: {topic[:50]}...",
        "topic": topic,
        "level": level,
        "moduleDurationMinutes": session_duration,
        "numberOfModules": number_of_modules,
        "contentPath": content_path,
        "backgroundImage": None,
        "isPublic": True,
        "status": "generating",
        "totalSessions": 0,
        "examQuestionCount": 0,
        "averageRating": None,
        "reviewCount": 0,
        "createdAt": now,
        "updatedAt": now,
    }

    course_ref.set(initial_course)

    print(f"[{course_id}] Starting course generation...")

    try:
        # Step 1: Generate course structure
        print(f"[{course_id}] Step 1: Generating course structure...")
        course_ref.update({
            "generationStep": "structure",
            "generationProgress": 0,
            "updatedAt": datetime.utcnow(),
        })

        structure = generate_course_structure(topic, level, number_of_modules)
        course_title = structure.get("title", topic)
        structure_modules = structure.get("modules", [])

        course_ref.update({
            "title": course_title,
            "totalSessions": len(structure_modules),
            "updatedAt": datetime.utcnow(),
        })

        # Step 2: Generate content for each module
        num_questions_per_module = max(3, session_duration // 5)
        completed_modules = []

        for i, mod in enumerate(structure_modules):
            module_num = i + 1
            print(f"[{course_id}] Step 2.{module_num}: Generating module {module_num}/{len(structure_modules)}...")

            course_ref.update({
                "generationStep": f"module_{module_num}",
                "generationProgress": module_num,
                "updatedAt": datetime.utcnow(),
            })

            # Generate content
            content = generate_module_content(
                topic=topic,
                level=level,
                module_title=mod["title"],
                module_overview=mod.get("overview", ""),
                module_duration=session_duration,
            )

            # Generate questions for this module
            questions = generate_module_questions(
                module_title=mod["title"],
                module_content=content,
                num_questions=num_questions_per_module,
            )

            completed_modules.append({
                "title": mod["title"],
                "content": content,
                "questions": questions,
            })

        # Step 3: Generate exam questions
        print(f"[{course_id}] Step 3: Generating final exam...")
        course_ref.update({
            "generationStep": "exam",
            "updatedAt": datetime.utcnow(),
        })

        modules_summary = "\n".join([
            f"- {m['title']}" for m in completed_modules
        ])
        exam_questions = generate_exam_questions(course_title, modules_summary)

        # Step 4: Build and save markdown
        print(f"[{course_id}] Step 4: Saving content...")
        course_ref.update({
            "generationStep": "saving",
            "updatedAt": datetime.utcnow(),
        })

        markdown = build_course_markdown(
            title=course_title,
            modules=completed_modules,
            exam_questions=exam_questions,
        )

        bucket = get_storage_bucket()
        blob = bucket.blob(content_path)
        blob.upload_from_string(
            markdown,
            content_type="text/markdown",
        )

        # Step 5: Mark as ready
        course_ref.update({
            "status": "ready",
            "generationStep": "complete",
            "examQuestionCount": len(exam_questions),
            "updatedAt": datetime.utcnow(),
        })

        print(f"[{course_id}] Course generation complete!")

        return {
            "courseId": course_id,
            "status": "ready",
        }

    except Exception as e:
        print(f"[{course_id}] Course generation failed: {e}")
        course_ref.update({
            "status": "failed",
            "updatedAt": datetime.utcnow(),
        })
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.INTERNAL,
            message=f"Course generation failed: {str(e)}",
        )


@https_fn.on_call(
    region="europe-west1",
    memory=options.MemoryOption.GB_1,
    timeout_sec=540,
)
def regenerateCourse(req: https_fn.CallableRequest) -> dict:
    """Regenerate a failed course.

    Args:
        req: Firebase callable request with data containing:
            - courseId: ID of the failed course to regenerate

    Returns:
        dict with courseId and status
    """
    if not req.auth:
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.UNAUTHENTICATED,
            message="Must be logged in",
        )

    user_id = req.auth.uid
    course_id = req.data.get("courseId")

    if not course_id:
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
            message="Course ID is required",
        )

    db = get_firestore()
    course_ref = db.collection("courses").document(course_id)
    course_doc = course_ref.get()

    if not course_doc.exists:
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.NOT_FOUND,
            message="Course not found",
        )

    course = course_doc.to_dict()

    if course.get("creatorId") != user_id:
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.PERMISSION_DENIED,
            message="Not your course",
        )

    if course.get("status") != "failed":
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.FAILED_PRECONDITION,
            message="Can only regenerate failed courses",
        )

    # Reset status and regenerate
    from datetime import datetime

    course_ref.update({
        "status": "generating",
        "updatedAt": datetime.utcnow(),
    })

    try:
        topic = course.get("topic")
        level = course.get("level")
        session_duration = course.get("moduleDurationMinutes", course.get("sessionDurationMinutes", 30))
        number_of_modules = course.get("numberOfModules", 5)
        content_path = course.get("contentPath")

        # Step 1: Generate course structure
        print(f"[{course_id}] Regenerating - Step 1: Course structure...")
        course_ref.update({
            "generationStep": "structure",
            "generationProgress": 0,
            "updatedAt": datetime.utcnow(),
        })

        structure = generate_course_structure(topic, level, number_of_modules)
        course_title = structure.get("title", topic)
        structure_modules = structure.get("modules", [])

        course_ref.update({
            "title": course_title,
            "totalSessions": len(structure_modules),
            "updatedAt": datetime.utcnow(),
        })

        # Step 2: Generate content for each module
        num_questions_per_module = max(3, session_duration // 5)
        completed_modules = []

        for i, mod in enumerate(structure_modules):
            module_num = i + 1
            print(f"[{course_id}] Regenerating - Module {module_num}/{len(structure_modules)}...")

            course_ref.update({
                "generationStep": f"module_{module_num}",
                "generationProgress": module_num,
                "updatedAt": datetime.utcnow(),
            })

            content = generate_module_content(
                topic=topic,
                level=level,
                module_title=mod["title"],
                module_overview=mod.get("overview", ""),
                module_duration=session_duration,
            )

            questions = generate_module_questions(
                module_title=mod["title"],
                module_content=content,
                num_questions=num_questions_per_module,
            )

            completed_modules.append({
                "title": mod["title"],
                "content": content,
                "questions": questions,
            })

        # Step 3: Generate exam
        print(f"[{course_id}] Regenerating - Final exam...")
        course_ref.update({
            "generationStep": "exam",
            "updatedAt": datetime.utcnow(),
        })

        modules_summary = "\n".join([f"- {m['title']}" for m in completed_modules])
        exam_questions = generate_exam_questions(course_title, modules_summary)

        # Step 4: Save
        print(f"[{course_id}] Regenerating - Saving...")
        course_ref.update({
            "generationStep": "saving",
            "updatedAt": datetime.utcnow(),
        })

        markdown = build_course_markdown(
            title=course_title,
            modules=completed_modules,
            exam_questions=exam_questions,
        )

        bucket = get_storage_bucket()
        blob = bucket.blob(content_path)
        blob.upload_from_string(
            markdown,
            content_type="text/markdown",
        )

        course_ref.update({
            "status": "ready",
            "generationStep": "complete",
            "examQuestionCount": len(exam_questions),
            "updatedAt": datetime.utcnow(),
        })

        print(f"[{course_id}] Regeneration complete!")

        return {
            "courseId": course_id,
            "status": "ready",
        }

    except Exception as e:
        print(f"[{course_id}] Regeneration failed: {e}")
        course_ref.update({
            "status": "failed",
            "updatedAt": datetime.utcnow(),
        })
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.INTERNAL,
            message=f"Regeneration failed: {str(e)}",
        )


@https_fn.on_call(region="europe-west1")
def deleteAccount(req: https_fn.CallableRequest) -> dict:
    """Delete a user's account and all associated data.

    Args:
        req: Firebase callable request

    Returns:
        dict with success status
    """
    if not req.auth:
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.UNAUTHENTICATED,
            message="Must be logged in",
        )

    user_id = req.auth.uid

    try:
        db = get_firestore()

        # Mark all user's courses as deleted
        courses = db.collection("courses").where("creatorId", "==", user_id).stream()
        batch = db.batch()

        from datetime import datetime
        now = datetime.utcnow()

        for course in courses:
            batch.update(course.reference, {
                "status": "deleted",
                "updatedAt": now,
            })

        # Delete user's progress subcollection
        progress_docs = db.collection("users").document(user_id).collection("progress").stream()
        for doc in progress_docs:
            batch.delete(doc.reference)

        # Delete user document
        batch.delete(db.collection("users").document(user_id))

        batch.commit()

        # Delete Firebase Auth account
        from firebase_admin import auth
        auth.delete_user(user_id)

        return {"success": True}

    except Exception as e:
        print(f"Delete account error: {e}")
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.INTERNAL,
            message="Failed to delete account",
        )
