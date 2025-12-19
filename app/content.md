# Advanced Python Patterns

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
