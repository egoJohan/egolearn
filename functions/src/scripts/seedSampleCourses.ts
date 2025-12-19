/**
 * Sample Course Seeder
 *
 * Creates sample courses in Firestore for development and testing.
 * Run with: npx ts-node src/scripts/seedSampleCourses.ts
 */

import * as admin from 'firebase-admin';

// Initialize Firebase Admin (uses emulator if FIRESTORE_EMULATOR_HOST is set)
if (!admin.apps.length) {
  admin.initializeApp({
    projectId: 'demo-egopedia',
  });
}

const db = admin.firestore();
const storage = admin.storage();

interface SampleCourse {
  title: string;
  topic: string;
  level: number;
  sessionDurationMinutes: number;
  content: string;
  totalSessions: number;
  examQuestionCount: number;
}

const sampleCourses: SampleCourse[] = [
  {
    title: 'Introduction to TypeScript',
    topic: 'Learn TypeScript fundamentals including types, interfaces, and generics',
    level: 1,
    sessionDurationMinutes: 15,
    totalSessions: 4,
    examQuestionCount: 5,
    content: `# Session 1: What is TypeScript?

TypeScript is a strongly typed programming language that builds on JavaScript, giving you better tooling at any scale.

## Why TypeScript?

JavaScript is a dynamically typed language, which means variables can change types during runtime. While this offers flexibility, it can also lead to bugs that are difficult to catch until runtime.

TypeScript adds **static type checking** to JavaScript, allowing you to catch errors during development rather than at runtime.

## Key Benefits

- **Early Error Detection**: Catch type-related bugs before running your code
- **Better IDE Support**: Get intelligent code completion and refactoring tools
- **Self-Documenting Code**: Types serve as inline documentation
- **Gradual Adoption**: You can add TypeScript to existing JavaScript projects incrementally

## Your First TypeScript Code

\`\`\`typescript
// JavaScript
let message = "Hello";
message = 42; // No error, but might cause issues

// TypeScript
let message: string = "Hello";
message = 42; // Error: Type 'number' is not assignable to type 'string'
\`\`\`

### Question: Why use TypeScript?

Which of the following is a primary benefit of using TypeScript over JavaScript?

- **Catches type errors at compile time** (correct)
- Makes code run faster
- Reduces file size
- Removes the need for testing

---

# Session 2: Basic Types

TypeScript provides several basic types to annotate your variables.

## Primitive Types

\`\`\`typescript
// String
let name: string = "Alice";

// Number (includes integers and floats)
let age: number = 25;
let price: number = 19.99;

// Boolean
let isActive: boolean = true;

// Null and Undefined
let nothing: null = null;
let notDefined: undefined = undefined;
\`\`\`

## Arrays

\`\`\`typescript
// Array of numbers
let scores: number[] = [95, 87, 92];

// Alternative syntax
let names: Array<string> = ["Alice", "Bob", "Charlie"];
\`\`\`

## Any and Unknown

\`\`\`typescript
// 'any' disables type checking (use sparingly!)
let flexible: any = "hello";
flexible = 42; // OK, but defeats the purpose

// 'unknown' is safer - requires type checking before use
let mystery: unknown = getData();
if (typeof mystery === "string") {
  console.log(mystery.toUpperCase()); // OK after check
}
\`\`\`

### Question: Array Types

How do you declare an array of strings in TypeScript?

- \`let arr: string = []\`
- **\`let arr: string[] = []\`** (correct)
- \`let arr: [string] = []\`
- \`let arr: Array = []\`

---

# Session 3: Interfaces and Type Aliases

Interfaces and type aliases let you define custom types for complex data structures.

## Interfaces

\`\`\`typescript
interface User {
  id: number;
  name: string;
  email: string;
  isAdmin?: boolean; // Optional property
}

const user: User = {
  id: 1,
  name: "Alice",
  email: "alice@example.com"
};
\`\`\`

## Type Aliases

\`\`\`typescript
type Point = {
  x: number;
  y: number;
};

type ID = string | number; // Union type

const userId: ID = "abc123";
const postId: ID = 42;
\`\`\`

## Interface vs Type

Both can define object shapes, but:
- **Interfaces** can be extended and merged
- **Type aliases** can represent unions, primitives, and tuples

\`\`\`typescript
// Interface extension
interface Animal {
  name: string;
}

interface Dog extends Animal {
  breed: string;
}

// Type intersection
type Animal = { name: string };
type Dog = Animal & { breed: string };
\`\`\`

### Question: Optional Properties

How do you mark a property as optional in an interface?

- Add \`optional\` keyword before the property
- **Add \`?\` after the property name** (correct)
- Wrap the type in \`Optional<>\`
- Use \`undefined\` as the type

---

# Session 4: Generics

Generics allow you to write reusable code that works with multiple types.

## The Problem

\`\`\`typescript
// Without generics, you might write multiple functions
function getFirstNumber(arr: number[]): number {
  return arr[0];
}

function getFirstString(arr: string[]): string {
  return arr[0];
}
\`\`\`

## Generic Solution

\`\`\`typescript
// One function that works with any type
function getFirst<T>(arr: T[]): T {
  return arr[0];
}

const num = getFirst([1, 2, 3]); // type: number
const str = getFirst(["a", "b"]); // type: string
\`\`\`

## Generic Interfaces

\`\`\`typescript
interface ApiResponse<T> {
  data: T;
  status: number;
  message: string;
}

const userResponse: ApiResponse<User> = {
  data: { id: 1, name: "Alice", email: "alice@example.com" },
  status: 200,
  message: "Success"
};
\`\`\`

## Generic Constraints

\`\`\`typescript
// Ensure T has a 'length' property
function logLength<T extends { length: number }>(item: T): void {
  console.log(item.length);
}

logLength("hello"); // OK
logLength([1, 2, 3]); // OK
logLength(42); // Error: number doesn't have 'length'
\`\`\`

### Question: Generics

What does \`<T>\` represent in a generic function?

- A specific type called T
- **A type parameter that can be any type** (correct)
- A tuple type
- A template literal

---

# Final Exam

## Question 1
What file extension is used for TypeScript files?

- .js
- **.ts** (correct)
- .typescript
- .type

## Question 2
Which type should you avoid using because it disables type checking?

- unknown
- never
- **any** (correct)
- void

## Question 3
What is the correct way to type a function parameter?

- \`function greet(name string)\`
- **\`function greet(name: string)\`** (correct)
- \`function greet(string name)\`
- \`function greet<string>(name)\`

## Question 4
How do you create a union type?

- \`type ID = string && number\`
- **\`type ID = string | number\`** (correct)
- \`type ID = string + number\`
- \`type ID = union<string, number>\`

## Question 5
What keyword is used to make an interface property optional?

- optional
- **?** (correct)
- maybe
- undefined
`,
  },
  {
    title: 'Git Essentials for Beginners',
    topic: 'Master version control with Git - commits, branches, and collaboration',
    level: 1,
    sessionDurationMinutes: 10,
    totalSessions: 3,
    examQuestionCount: 4,
    content: `# Session 1: Getting Started with Git

Git is a distributed version control system that tracks changes in your code and enables collaboration.

## What is Version Control?

Imagine you're writing a document and want to:
- Save different versions
- Go back to a previous version if something breaks
- Work with others without overwriting each other's work

That's exactly what Git does for code!

## Installing Git

**Mac**: \`brew install git\`
**Ubuntu**: \`sudo apt install git\`
**Windows**: Download from git-scm.com

## Initial Setup

\`\`\`bash
# Set your identity
git config --global user.name "Your Name"
git config --global user.email "your@email.com"
\`\`\`

## Creating Your First Repository

\`\`\`bash
# Create a new project folder
mkdir my-project
cd my-project

# Initialize Git
git init

# Check status
git status
\`\`\`

You now have a Git repository! The \`.git\` folder contains all version history.

### Question: Initializing Git

What command creates a new Git repository in the current folder?

- \`git new\`
- \`git create\`
- **\`git init\`** (correct)
- \`git start\`

---

# Session 2: Commits and History

A **commit** is a snapshot of your code at a specific point in time.

## The Git Workflow

1. **Working Directory**: Where you edit files
2. **Staging Area**: Where you prepare changes for commit
3. **Repository**: Where commits are stored permanently

## Making Your First Commit

\`\`\`bash
# Create a file
echo "Hello, Git!" > README.md

# Stage the file (add to staging area)
git add README.md

# Commit with a message
git commit -m "Add README file"
\`\`\`

## Viewing History

\`\`\`bash
# See commit history
git log

# Compact view
git log --oneline

# See what changed in a commit
git show <commit-hash>
\`\`\`

## Common Commands

\`\`\`bash
# Stage all changes
git add .

# See what's staged
git status

# See differences
git diff

# Undo staging
git reset HEAD <file>
\`\`\`

### Question: Staging Files

What command stages all changed files for commit?

- \`git commit -a\`
- \`git stage .\`
- **\`git add .\`** (correct)
- \`git push .\`

---

# Session 3: Branches and Merging

Branches let you work on features in isolation without affecting the main code.

## Why Branches?

- Work on new features without breaking main code
- Experiment safely
- Collaborate without conflicts

## Branch Commands

\`\`\`bash
# List branches
git branch

# Create a new branch
git branch feature-login

# Switch to a branch
git checkout feature-login

# Create and switch in one command
git checkout -b feature-signup

# Modern alternative
git switch feature-login
git switch -c new-feature
\`\`\`

## Merging Branches

\`\`\`bash
# Switch to main branch
git checkout main

# Merge feature branch into main
git merge feature-login
\`\`\`

## Handling Conflicts

When Git can't auto-merge, you'll see conflict markers:

\`\`\`
<<<<<<< HEAD
Your changes
=======
Their changes
>>>>>>> feature-branch
\`\`\`

Edit the file to resolve, then:

\`\`\`bash
git add <resolved-file>
git commit -m "Resolve merge conflict"
\`\`\`

### Question: Creating Branches

What command creates a new branch AND switches to it?

- \`git branch -new feature\`
- \`git create feature\`
- **\`git checkout -b feature\`** (correct)
- \`git switch feature\`

---

# Final Exam

## Question 1
What does \`git status\` show you?

- Commit history
- **Current state of working directory and staging area** (correct)
- Remote repository URL
- Branch differences

## Question 2
What is the staging area used for?

- Storing remote branches
- **Preparing changes before committing** (correct)
- Running tests
- Deploying code

## Question 3
How do you save changes with a message?

- \`git save -m "message"\`
- \`git push -m "message"\`
- **\`git commit -m "message"\`** (correct)
- \`git add -m "message"\`

## Question 4
What command combines changes from another branch?

- \`git combine\`
- \`git join\`
- **\`git merge\`** (correct)
- \`git unite\`
`,
  },
  {
    title: 'Understanding REST APIs',
    topic: 'Learn how REST APIs work, HTTP methods, status codes, and best practices',
    level: 2,
    sessionDurationMinutes: 12,
    totalSessions: 3,
    examQuestionCount: 5,
    content: `# Session 1: What is a REST API?

REST (Representational State Transfer) is an architectural style for building web services.

## APIs Explained

An **API** (Application Programming Interface) is a contract between two software systems. It defines:
- What requests you can make
- What data you'll receive back
- How to authenticate

## REST Principles

1. **Client-Server**: Separation of concerns
2. **Stateless**: Each request contains all needed information
3. **Uniform Interface**: Consistent way to interact with resources
4. **Layered System**: Client doesn't know if it's talking to the end server

## Resources and URLs

In REST, everything is a **resource** identified by a URL:

\`\`\`
https://api.example.com/users          # Collection of users
https://api.example.com/users/123      # Specific user
https://api.example.com/users/123/posts # User's posts
\`\`\`

## JSON Format

REST APIs typically use JSON for data exchange:

\`\`\`json
{
  "id": 123,
  "name": "Alice",
  "email": "alice@example.com",
  "createdAt": "2024-01-15T10:30:00Z"
}
\`\`\`

### Question: REST Resources

In REST, what does a URL like \`/users/123\` represent?

- A database table
- **A specific user resource** (correct)
- A user interface page
- A function call

---

# Session 2: HTTP Methods

HTTP methods define what action to perform on a resource.

## The Main Methods

| Method | Purpose | Example |
|--------|---------|---------|
| GET | Read data | Get user profile |
| POST | Create new | Create new user |
| PUT | Replace | Update entire user |
| PATCH | Partial update | Change user's email |
| DELETE | Remove | Delete user |

## GET - Reading Data

\`\`\`http
GET /users HTTP/1.1
Host: api.example.com

Response:
[
  {"id": 1, "name": "Alice"},
  {"id": 2, "name": "Bob"}
]
\`\`\`

## POST - Creating Data

\`\`\`http
POST /users HTTP/1.1
Content-Type: application/json

{
  "name": "Charlie",
  "email": "charlie@example.com"
}

Response: 201 Created
{
  "id": 3,
  "name": "Charlie",
  "email": "charlie@example.com"
}
\`\`\`

## PUT vs PATCH

- **PUT**: Replaces the entire resource
- **PATCH**: Updates only specified fields

\`\`\`http
# PUT - must send complete object
PUT /users/3
{"name": "Charles", "email": "charles@example.com"}

# PATCH - send only what changed
PATCH /users/3
{"name": "Charles"}
\`\`\`

### Question: HTTP Methods

Which HTTP method should you use to create a new resource?

- GET
- **POST** (correct)
- PUT
- DELETE

---

# Session 3: Status Codes and Best Practices

HTTP status codes tell you if a request succeeded or failed, and why.

## Status Code Categories

| Range | Category | Meaning |
|-------|----------|---------|
| 2xx | Success | Request worked |
| 3xx | Redirect | Go somewhere else |
| 4xx | Client Error | You did something wrong |
| 5xx | Server Error | Server had a problem |

## Common Status Codes

**Success:**
- \`200 OK\` - Request succeeded
- \`201 Created\` - Resource was created
- \`204 No Content\` - Success, nothing to return

**Client Errors:**
- \`400 Bad Request\` - Invalid request syntax
- \`401 Unauthorized\` - Authentication required
- \`403 Forbidden\` - No permission
- \`404 Not Found\` - Resource doesn't exist
- \`422 Unprocessable Entity\` - Validation failed

**Server Errors:**
- \`500 Internal Server Error\` - Generic server error
- \`503 Service Unavailable\` - Server is down

## Best Practices

1. **Use nouns for URLs**: \`/users\` not \`/getUsers\`
2. **Use plural names**: \`/users\` not \`/user\`
3. **Version your API**: \`/v1/users\`
4. **Return appropriate status codes**
5. **Provide meaningful error messages**:

\`\`\`json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Email is invalid",
    "field": "email"
  }
}
\`\`\`

### Question: Status Codes

What status code indicates a resource was not found?

- 400
- 401
- **404** (correct)
- 500

---

# Final Exam

## Question 1
What does REST stand for?

- Remote State Transfer
- **Representational State Transfer** (correct)
- Request State Transfer
- Resource State Transfer

## Question 2
Which HTTP method is idempotent (same result if called multiple times)?

- POST
- **GET** (correct)
- Neither
- Both

## Question 3
What status code range indicates client errors?

- 2xx
- 3xx
- **4xx** (correct)
- 5xx

## Question 4
What format do REST APIs typically use for data?

- XML
- CSV
- **JSON** (correct)
- HTML

## Question 5
Which is the correct RESTful URL design?

- \`/getUsers\`
- \`/user/list\`
- **\`/users\`** (correct)
- \`/api?action=getUsers\`
`,
  },
];

async function seedCourses() {
  console.log('Seeding sample courses...\n');

  // Create a demo user ID
  const demoUserId = 'demo-user-001';

  for (const course of sampleCourses) {
    const courseId = `sample-${Date.now()}-${Math.random().toString(36).substring(7)}`;
    const contentPath = `courses/${courseId}/content.md`;

    // Create course document
    const courseData = {
      creatorId: demoUserId,
      title: course.title,
      topic: course.topic,
      level: course.level,
      sessionDurationMinutes: course.sessionDurationMinutes,
      contentPath,
      backgroundImage: null,
      isPublic: true,
      status: 'ready',
      totalSessions: course.totalSessions,
      examQuestionCount: course.examQuestionCount,
      averageRating: null,
      reviewCount: 0,
      createdAt: admin.firestore.Timestamp.now(),
      updatedAt: admin.firestore.Timestamp.now(),
    };

    await db.collection('courses').doc(courseId).set(courseData);
    console.log(`Created course: ${course.title} (${courseId})`);

    // Upload content to Storage (if not using emulator, this would need a bucket)
    try {
      const bucket = storage.bucket();
      const file = bucket.file(contentPath);
      await file.save(course.content, {
        contentType: 'text/markdown',
      });
      console.log(`  -> Uploaded content to ${contentPath}`);
    } catch (error) {
      console.log(`  -> Note: Storage upload skipped (emulator may not be running)`);
      // Store content in Firestore as fallback for development
      await db.collection('courses').doc(courseId).collection('_dev').doc('content').set({
        markdown: course.content,
      });
      console.log(`  -> Stored content in Firestore as fallback`);
    }

    console.log('');
  }

  console.log('Done! Created', sampleCourses.length, 'sample courses.');
}

// Run if executed directly
seedCourses()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error('Error seeding courses:', error);
    process.exit(1);
  });
