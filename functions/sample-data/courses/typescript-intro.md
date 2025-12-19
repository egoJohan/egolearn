# Session 1: What is TypeScript?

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

```typescript
// JavaScript
let message = "Hello";
message = 42; // No error, but might cause issues

// TypeScript
let message: string = "Hello";
message = 42; // Error: Type 'number' is not assignable to type 'string'
```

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

```typescript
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
```

## Arrays

```typescript
// Array of numbers
let scores: number[] = [95, 87, 92];

// Alternative syntax
let names: Array<string> = ["Alice", "Bob", "Charlie"];
```

## Any and Unknown

```typescript
// 'any' disables type checking (use sparingly!)
let flexible: any = "hello";
flexible = 42; // OK, but defeats the purpose

// 'unknown' is safer - requires type checking before use
let mystery: unknown = getData();
if (typeof mystery === "string") {
  console.log(mystery.toUpperCase()); // OK after check
}
```

### Question: Array Types

How do you declare an array of strings in TypeScript?

- `let arr: string = []`
- **`let arr: string[] = []`** (correct)
- `let arr: [string] = []`
- `let arr: Array = []`

---

# Session 3: Interfaces and Type Aliases

Interfaces and type aliases let you define custom types for complex data structures.

## Interfaces

```typescript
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
```

## Type Aliases

```typescript
type Point = {
  x: number;
  y: number;
};

type ID = string | number; // Union type

const userId: ID = "abc123";
const postId: ID = 42;
```

## Interface vs Type

Both can define object shapes, but:
- **Interfaces** can be extended and merged
- **Type aliases** can represent unions, primitives, and tuples

```typescript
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
```

### Question: Optional Properties

How do you mark a property as optional in an interface?

- Add `optional` keyword before the property
- **Add `?` after the property name** (correct)
- Wrap the type in `Optional<>`
- Use `undefined` as the type

---

# Session 4: Generics

Generics allow you to write reusable code that works with multiple types.

## The Problem

```typescript
// Without generics, you might write multiple functions
function getFirstNumber(arr: number[]): number {
  return arr[0];
}

function getFirstString(arr: string[]): string {
  return arr[0];
}
```

## Generic Solution

```typescript
// One function that works with any type
function getFirst<T>(arr: T[]): T {
  return arr[0];
}

const num = getFirst([1, 2, 3]); // type: number
const str = getFirst(["a", "b"]); // type: string
```

## Generic Interfaces

```typescript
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
```

## Generic Constraints

```typescript
// Ensure T has a 'length' property
function logLength<T extends { length: number }>(item: T): void {
  console.log(item.length);
}

logLength("hello"); // OK
logLength([1, 2, 3]); // OK
logLength(42); // Error: number doesn't have 'length'
```

### Question: Generics

What does `<T>` represent in a generic function?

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

- `function greet(name string)`
- **`function greet(name: string)`** (correct)
- `function greet(string name)`
- `function greet<string>(name)`

## Question 4
How do you create a union type?

- `type ID = string && number`
- **`type ID = string | number`** (correct)
- `type ID = string + number`
- `type ID = union<string, number>`

## Question 5
What keyword is used to make an interface property optional?

- optional
- **?** (correct)
- maybe
- undefined
