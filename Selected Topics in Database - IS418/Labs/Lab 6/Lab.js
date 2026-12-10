/* ==============================================================================
CAIRO UNIVERSITY - FACULTY OF COMPUTING AND ARTIFICIAL INTELLIGENCE (FCAI)
Information Systems Department
SIS418: Selected Topics in Data Engineering - Spring 2026
Lab 6 & 7: NoSQL Databases (MongoDB)
============================================================================== */

/* Prerequisites & Connection:
   - MongoDB Community Server running on default port: mongodb://localhost:27017
   - MongoDB Shell (mongosh) or MongoDB Compass
   - Verify shell installation in terminal: mongosh --version
   - Connect via terminal: mongosh
*/

// ==============================================================================
// 1. DATABASES COMMANDS
// ==============================================================================

// Show all databases
show dbs;

// Create / Switch to database (created physically only after inserting data)
use universityDB;

// Show current active database
db;


// ==============================================================================
// 2. COLLECTIONS COMMANDS
// ==============================================================================

// Show all collections in the current database
show collections;

// Create collections explicitly
db.createCollection("students");
db.createCollection("courses");

// Drop a collection (example)
// db.students.drop();


// ==============================================================================
// 3. INSERT OPERATIONS (CREATE)
// ==============================================================================

// insertOne: Insert a single student document
db.students.insertOne({
    studentId: 2023001,
    name: "Ahmed Ali",
    level: 4,
    department: "CS",
    GPA: 3.4
});

// insertOne: Insert a document with nested objects (address) and arrays (phones)
db.students.insertOne({
    studentId: 2023006,
    name: "Nada",
    department: "CS",
    level: 4,
    email: "nada@uni.edu",
    address: { city: "Cairo", district: "Nasr City" },
    phones: ["0100-111-222", "0111-333-444"]
});

// insertMany: Insert multiple student documents at once
db.students.insertMany([
    { studentId: 2023002, name: "Mona Hassan", level: 4, department: "IS", GPA: 3.7, email: "mona@uni.edu" },
    { studentId: 2023003, name: "Omar Adel", level: 3, department: "CS", GPA: 2.8, email: "omar@uni.edu" },
    { studentId: 2023004, name: "Sara Mohamed", level: 4, department: "AI", GPA: 3.9, email: "salma@uni.edu" }
]);


// ==============================================================================
// 4. FIND OPERATIONS (READ)
// ==============================================================================

// Find all documents (SQL: SELECT * FROM students;)
db.students.find();

// Find with filter (SQL: SELECT * FROM students WHERE department = 'CS';)
db.students.find({ department: "CS" });

// Projection: Select specific fields (SQL: SELECT name, GPA FROM students WHERE level = 4;)
db.students.find(
    { level: 4 },
    { name: 1, GPA: 1, _id: 0 }
);

// findOne: Retrieve the first matching document
db.students.findOne({ studentId: 2023001 });


// ==============================================================================
// 5. SORTING, LIMITING, AND SKIPPING
// ==============================================================================

// Sort by GPA descending (-1 = descending, 1 = ascending)
db.students.find().sort({ GPA: -1 });

// Limit results to 2 documents
db.students.find().limit(2);

// Skip the first document
db.students.find().skip(1);

// Pagination example (sort, skip first 20, return next 10)
db.students.find().sort({ GPA: -1 }).skip(20).limit(10);


// ==============================================================================
// 6. COMPARISON OPERATORS
// ==============================================================================

// $gt (greater than), $gte (>=), $lt (<), $lte (<=)
db.students.find({ GPA: { $gt: 3.5 } });

// $ne (not equal)
db.students.find({ department: { $ne: "CS" } });

// $in and $nin (matches / does not match any value in array)
db.students.find({ department: { $in: ["CS", "AI"] } });
db.students.find({ level: { $nin: [3] } });

// $exists (check if field exists in document)
db.students.find({ GPA: { $exists: true } });


// ==============================================================================
// 7. LOGICAL OPERATORS
// ==============================================================================

// $or: Match at least one condition
db.students.find({
    $or: [
        { department: "CS" },
        { GPA: { $gt: 3.8 } }
    ]
});

// $and (implicit): Match all specified conditions
db.students.find({ level: 4, GPA: { $gte: 3.5 } });


// ==============================================================================
// 8. $expr (FIELD-TO-FIELD COMPARISON)
// ==============================================================================

// Compare two fields within the same document (GPA > level)
db.students.find({
    $expr: { $gt: ["$GPA", "$level"] }
});


// ==============================================================================
// 9. COUNT DOCUMENTS
// ==============================================================================

// Count all documents in the collection
db.students.countDocuments();

// Count documents matching a filter
db.students.countDocuments({ level: 4 });


// ==============================================================================
// 10. UPDATE OPERATIONS
// ==============================================================================

// $set: Add or modify a field in a single document
db.students.updateOne(
    { studentId: 2023001 },
    { $set: { email: "ahmed@cu.edu.eg" } }
);

// $inc: Increment a numeric field
db.students.updateOne(
    { studentId: 2023002 },
    { $inc: { GPA: 0.1 } }
);

// $rename: Rename a field across all documents
db.students.updateMany(
    {},
    { $rename: { "GPA": "gpa" } }
);

// $set (updateMany): Add a new field to all existing documents
db.students.updateMany(
    {},
    { $set: { graduated: true } }
);

// $unset: Remove a field from a document
db.students.updateOne(
    { studentId: 2023003 },
    { $unset: { email: "" } }
);


// ==============================================================================
// 11. ARRAYS & EMBEDDED DOCUMENTS
// ==============================================================================

// Insert an array field into a document
db.students.updateOne(
    { studentId: 2023001 },
    { $set: { courses: ["DB", "AI", "ML"] } }
);

// $push: Append a new element to an existing array
db.students.updateOne(
    { studentId: 2023001 },
    { $push: { courses: "Cloud" } }
);


// ==============================================================================
// 12. REPLACE DOCUMENT
// ==============================================================================

// replaceOne: Replaces the entire document (except _id)
db.students.replaceOne(
    { studentId: 2023004 },
    { studentId: 2023004, name: "Sara Mohamed", level: 4, department: "AI" }
);


// ==============================================================================
// 13. DELETE OPERATIONS
// ==============================================================================
// Note: Delete operations in MongoDB are permanent and cannot be rolled back.

// deleteOne: Delete a single matching document
db.students.deleteOne({ studentId: 2023003 });

// deleteMany: Delete all documents matching the filter
db.students.deleteMany({ level: 3 });


// ==============================================================================
// 14. CLEANUP (Optional drop operations)
// ==============================================================================
/*
db.students.drop();
db.courses.drop();
db.dropDatabase();
*/