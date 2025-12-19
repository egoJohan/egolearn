# Session 1: What is a REST API?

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

```
https://api.example.com/users          # Collection of users
https://api.example.com/users/123      # Specific user
https://api.example.com/users/123/posts # User's posts
```

## JSON Format

REST APIs typically use JSON for data exchange:

```json
{
  "id": 123,
  "name": "Alice",
  "email": "alice@example.com",
  "createdAt": "2024-01-15T10:30:00Z"
}
```

### Question: REST Resources

In REST, what does a URL like `/users/123` represent?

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

```http
GET /users HTTP/1.1
Host: api.example.com

Response:
[
  {"id": 1, "name": "Alice"},
  {"id": 2, "name": "Bob"}
]
```

## POST - Creating Data

```http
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
```

## PUT vs PATCH

- **PUT**: Replaces the entire resource
- **PATCH**: Updates only specified fields

```http
# PUT - must send complete object
PUT /users/3
{"name": "Charles", "email": "charles@example.com"}

# PATCH - send only what changed
PATCH /users/3
{"name": "Charles"}
```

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
- `200 OK` - Request succeeded
- `201 Created` - Resource was created
- `204 No Content` - Success, nothing to return

**Client Errors:**
- `400 Bad Request` - Invalid request syntax
- `401 Unauthorized` - Authentication required
- `403 Forbidden` - No permission
- `404 Not Found` - Resource doesn't exist
- `422 Unprocessable Entity` - Validation failed

**Server Errors:**
- `500 Internal Server Error` - Generic server error
- `503 Service Unavailable` - Server is down

## Best Practices

1. **Use nouns for URLs**: `/users` not `/getUsers`
2. **Use plural names**: `/users` not `/user`
3. **Version your API**: `/v1/users`
4. **Return appropriate status codes**
5. **Provide meaningful error messages**:

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Email is invalid",
    "field": "email"
  }
}
```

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

- `/getUsers`
- `/user/list`
- **`/users`** (correct)
- `/api?action=getUsers`
