#!/usr/bin/env python3
"""
Seed script for Egopedia sample courses.

Run: ./venv/bin/python seed_courses.py

Prerequisites:
1. pip install firebase-admin
2. gcloud auth application-default login
"""

import firebase_admin
from firebase_admin import firestore, storage

# Initialize Firebase using Application Default Credentials
firebase_admin.initialize_app(options={
    'projectId': 'egopedia-36a57',
    'storageBucket': 'egopedia-36a57.firebasestorage.app'
})

db = firestore.client()
bucket = storage.bucket()

# Sample courses
SAMPLE_COURSES = [
    {
        'id': 'sample-intro-javascript',
        'data': {
            'creatorId': 'sample-user',
            'title': 'Introduction to JavaScript',
            'topic': 'JavaScript basics for beginners',
            'level': 1,
            'moduleDurationMinutes': 15,
            'contentPath': 'courses/sample-intro-javascript/content.md',
            'backgroundImage': None,
            'isPublic': True,
            'status': 'ready',
            'totalModules': 3,
            'examQuestionCount': 5,
            'averageRating': 4.5,
            'reviewCount': 12,
            'createdAt': firestore.SERVER_TIMESTAMP,
            'updatedAt': firestore.SERVER_TIMESTAMP,
        },
        'content': '''# Introduction to JavaScript

JavaScript is the programming language of the web. In this course you'll learn the fundamentals of JavaScript programming, from basic syntax to writing your own functions.

## Module 1: What is JavaScript?

Learn what JavaScript is and write your first line of code.

### Why Learn JavaScript?

- **Most popular language** for web development
- Works in every web browser
- Can build websites, mobile apps, and servers
- Huge community and resources

### Your First Code

```javascript
console.log("Hello, World!");
```

This simple line prints a message. `console.log()` is like a megaphone for your code.

### Variables

Variables store information:

```javascript
let name = "Alice";
let age = 25;
console.log(name); // Outputs: Alice
```

### Questions

1. What does JavaScript do?
   - [ ] Makes coffee
   - [x] Makes websites interactive
   - [ ] Designs graphics
   - [ ] Writes emails

2. What does console.log() do?
   - [x] Outputs text to the console
   - [ ] Logs into a website
   - [ ] Creates a variable
   - [ ] Stops the program

## Module 2: Data Types

Explore the different types of data you can work with in JavaScript.

### Strings

Text wrapped in quotes:

```javascript
let greeting = "Hello";
let name = 'World';
```

### Numbers

Whole numbers or decimals:

```javascript
let count = 42;
let price = 19.99;
```

### Booleans

True or false values:

```javascript
let isRaining = true;
let isSunny = false;
```

### Arrays

Lists of items:

```javascript
let colors = ["red", "green", "blue"];
console.log(colors[0]); // Outputs: red
```

### Questions

1. Which is a valid string?
   - [x] "Hello"
   - [ ] Hello
   - [x] 'World'
   - [ ] 123

2. What type is `true`?
   - [ ] String
   - [ ] Number
   - [x] Boolean
   - [ ] Array

## Module 3: Functions

Learn how to create reusable blocks of code with functions.

### Creating a Function

```javascript
function sayHello(name) {
  console.log("Hello, " + name + "!");
}

sayHello("Alice"); // Outputs: Hello, Alice!
```

### Return Values

Functions can give back results:

```javascript
function add(a, b) {
  return a + b;
}

let sum = add(5, 3);
console.log(sum); // Outputs: 8
```

### Questions

1. What keyword creates a function?
   - [x] function
   - [ ] create
   - [ ] def
   - [ ] make

2. What does `return` do?
   - [ ] Stops the program
   - [x] Gives back a value from the function
   - [ ] Prints to console
   - [ ] Creates a variable

## Exam

1. JavaScript runs in:
   - [x] Web browsers
   - [ ] Microwave ovens
   - [ ] Only on servers
   - [ ] Microsoft Word

2. Which stores text?
   - [x] String
   - [ ] Number
   - [ ] Boolean
   - [ ] Function

3. What is `let colors = ["red", "blue"]`?
   - [ ] String
   - [ ] Number
   - [x] Array
   - [ ] Boolean

4. Functions are useful because:
   - [x] They make code reusable
   - [x] They organize code
   - [ ] They make code slower
   - [ ] They only work once

5. What outputs "Hi"?
   - [x] console.log("Hi")
   - [ ] print("Hi")
   - [ ] echo "Hi"
   - [ ] say("Hi")
'''
    },
    {
        'id': 'sample-intro-cooking',
        'data': {
            'creatorId': 'sample-user',
            'title': 'Basic Cooking Techniques',
            'topic': 'Essential cooking skills for beginners',
            'level': 1,
            'moduleDurationMinutes': 10,
            'contentPath': 'courses/sample-intro-cooking/content.md',
            'backgroundImage': None,
            'isPublic': True,
            'status': 'ready',
            'totalModules': 3,
            'examQuestionCount': 5,
            'averageRating': 4.8,
            'reviewCount': 24,
            'createdAt': firestore.SERVER_TIMESTAMP,
            'updatedAt': firestore.SERVER_TIMESTAMP,
        },
        'content': '''# Basic Cooking Techniques

Master the essential skills every home cook needs. This course covers knife skills, heat control, and seasoning - the foundation of great cooking.

## Module 1: Knife Skills

Learn to use a knife safely and efficiently - the foundation of cooking.

### Holding the Knife

**The Pinch Grip:**
1. Pinch the blade just above the handle with thumb and forefinger
2. Wrap remaining fingers around the handle
3. This gives you control and precision

### The Claw Technique

Protect your fingers while cutting:
1. Curl fingertips under, knuckles forward
2. Use knuckles as a guide for the blade
3. Slide hand back as you cut

### Basic Cuts

- **Dice**: Small cubes (for soups, sauces)
- **Julienne**: Thin matchsticks (for stir-fry)
- **Chiffonade**: Thin ribbons of herbs/leaves
- **Mince**: Very fine pieces (for garlic, herbs)

### Questions

1. What is the recommended knife grip?
   - [ ] Fist grip
   - [x] Pinch grip
   - [ ] Full fist around handle
   - [ ] Hold by the blade

2. The claw technique protects your:
   - [x] Fingers
   - [ ] Knife
   - [ ] Cutting board
   - [ ] Recipe

## Module 2: Heat Control

Understand how heat affects food and when to use different temperatures.

### Heat Levels

- **Low heat**: Simmering, melting butter, delicate sauces
- **Medium heat**: Sautéing vegetables, cooking eggs
- **High heat**: Searing meat, stir-frying, boiling water

### Signs of Proper Heat

**For sautéing:**
- Oil shimmers but doesn't smoke
- Food sizzles when added
- Vegetables become translucent

**For searing:**
- Pan is very hot
- Oil just begins to smoke
- Meat releases easily when properly browned

### Questions

1. What heat for searing meat?
   - [ ] Low
   - [ ] Medium
   - [x] High
   - [ ] No heat

2. What happens when you crowd the pan?
   - [ ] Food cooks faster
   - [x] Food steams instead of browns
   - [ ] Food tastes better
   - [ ] Nothing different

## Module 3: Seasoning

Learn how to use salt, acid, and fat to transform good food into great food.

### Salt

The most important seasoning:
- **Season early** - salt needs time to penetrate
- **Season in layers** - add a little at each stage
- **Taste as you go** - adjust throughout cooking

### Acid

Brightens flavors:
- Lemon juice
- Vinegar
- Wine

### The Balance

Great dishes balance:
- **Salt** - enhances all flavors
- **Acid** - adds brightness
- **Fat** - adds richness

### Questions

1. When should you add salt?
   - [ ] Only at the end
   - [ ] Never
   - [x] Throughout cooking, in layers
   - [ ] Only at the beginning

2. Acid (like lemon) does what to a dish?
   - [x] Brightens flavors
   - [ ] Makes it salty
   - [ ] Makes it heavy
   - [ ] Removes flavor

## Exam

1. The pinch grip involves:
   - [x] Pinching blade above handle
   - [ ] Holding only the handle
   - [ ] Gripping the blade tightly
   - [ ] Using two hands

2. Medium heat is best for:
   - [ ] Searing meat
   - [x] Sautéing vegetables
   - [ ] Boiling water rapidly
   - [ ] Melting butter

3. Crowding the pan causes:
   - [ ] Better browning
   - [x] Steaming instead of browning
   - [ ] Faster cooking
   - [ ] Better flavor

4. What brightens a dish?
   - [ ] More salt
   - [ ] More butter
   - [x] Acid like lemon
   - [ ] Sugar

5. Good seasoning is about:
   - [x] Balance of salt, acid, fat
   - [ ] Using as much salt as possible
   - [ ] Avoiding all fat
   - [ ] Only using pepper
'''
    },
    {
        'id': 'sample-advanced-python',
        'data': {
            'creatorId': 'sample-user',
            'title': 'Advanced Python Patterns',
            'topic': 'Design patterns and advanced concepts in Python',
            'level': 4,
            'moduleDurationMinutes': 20,
            'contentPath': 'courses/sample-advanced-python/content.md',
            'backgroundImage': None,
            'isPublic': True,
            'status': 'ready',
            'totalModules': 2,
            'examQuestionCount': 4,
            'averageRating': 4.2,
            'reviewCount': 8,
            'createdAt': firestore.SERVER_TIMESTAMP,
            'updatedAt': firestore.SERVER_TIMESTAMP,
        },
        'content': '''# Advanced Python Patterns

Explore advanced Python concepts including decorators, context managers, and metaclasses. This course is for experienced Python developers looking to deepen their understanding.

## Module 1: Decorators and Context Managers

Master two powerful Python patterns for modifying behavior and managing resources.

### Decorators

Decorators modify function behavior without changing the function itself.

### Basic Decorator Pattern

```python
def logger(func):
    def wrapper(*args, **kwargs):
        print(f"Calling {func.__name__}")
        result = func(*args, **kwargs)
        print(f"{func.__name__} returned {result}")
        return result
    return wrapper

@logger
def add(a, b):
    return a + b

add(2, 3)
# Output:
# Calling add
# add returned 5
```

### Preserving Function Metadata

```python
from functools import wraps

def logger(func):
    @wraps(func)
    def wrapper(*args, **kwargs):
        return func(*args, **kwargs)
    return wrapper
```

### Context Managers

Manage resources with guaranteed cleanup.

```python
from contextlib import contextmanager

@contextmanager
def timer():
    start = time.time()
    yield
    print(f"Elapsed: {time.time() - start:.2f}s")

with timer():
    expensive_operation()
```

### Questions

1. What does @wraps do?
   - [ ] Makes functions faster
   - [x] Preserves original function metadata
   - [ ] Repeats the function
   - [ ] Creates a context manager

2. Context managers guarantee:
   - [x] Cleanup code runs even if exception occurs
   - [ ] Code runs faster
   - [ ] No exceptions can occur
   - [ ] Functions are decorated

## Module 2: Metaclasses

Learn about classes that create classes - one of Python's most powerful features.

### What are Metaclasses

Classes that create classes.

### Singleton Pattern

```python
class SingletonMeta(type):
    _instances = {}

    def __call__(cls, *args, **kwargs):
        if cls not in cls._instances:
            cls._instances[cls] = super().__call__(*args, **kwargs)
        return cls._instances[cls]

class Database(metaclass=SingletonMeta):
    def __init__(self):
        self.connection = create_connection()

db1 = Database()
db2 = Database()
assert db1 is db2  # Same instance
```

### Questions

1. Metaclasses inherit from:
   - [ ] object
   - [x] type
   - [ ] ABC
   - [ ] Protocol

2. The singleton pattern ensures:
   - [ ] Multiple instances
   - [x] Only one instance exists
   - [ ] No instances can be created
   - [ ] Instances are immutable

## Exam

1. @wraps is used to:
   - [ ] Create context managers
   - [ ] Define metaclasses
   - [x] Preserve function metadata in decorators
   - [ ] Implement descriptors

2. __exit__ returning True:
   - [x] Suppresses any exception that occurred
   - [ ] Raises an exception
   - [ ] Has no effect
   - [ ] Prevents __enter__ from running

3. Metaclass __call__ is invoked when:
   - [ ] The class is defined
   - [x] An instance is created
   - [ ] A method is called
   - [ ] The module is imported

4. Decorators return:
   - [ ] The original function unchanged
   - [x] A new function that wraps the original
   - [ ] None
   - [ ] An exception
'''
    }
]


def seed_courses():
    print('Seeding sample courses...\n')

    for course in SAMPLE_COURSES:
        print(f"  {course['data']['title']}")

        # Upload content to Storage
        blob = bucket.blob(course['data']['contentPath'])
        blob.upload_from_string(course['content'], content_type='text/markdown')
        print(f"    ✓ Storage: {course['data']['contentPath']}")

        # Create Firestore document
        db.collection('courses').document(course['id']).set(course['data'])
        print(f"    ✓ Firestore: courses/{course['id']}")
        print()

    print('Done! Created 3 sample courses:')
    for c in SAMPLE_COURSES:
        print(f"  - {c['data']['title']} (Level {c['data']['level']})")


if __name__ == '__main__':
    seed_courses()
