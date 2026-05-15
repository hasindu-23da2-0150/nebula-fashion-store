rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    
    // ============================================================
    // 1.📦 PRODUCTS collection
    //    - Any authenticated user can read products.
    //    - No one can write products from the app (admin only).
    // ============================================================
    match /products/{document} {
      allow read: if request.auth != null;
      allow write: if false;
    }
    
    // ============================================================
    // 2.👤 USERS collection
    //    - Only the owner (logged‑in user) can read/write their own profile.
    //    - The document ID must match the user’s UID.
    // ============================================================
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // ============================================================
    // 3.📋 ORDERS collection
    //    - Read: only the owner can view their own orders.
    //    - Write: supports both creating a new order and updating an existing one.
    //      - When creating: the new order must contain the correct userId.
    //      - When updating: only the owner can change the order (e.g. status).
    // ============================================================
    match /orders/{orderId} {
      allow read: if request.auth != null && resource.data.userId == request.auth.uid;
      allow write: if request.auth != null && 
        (resource == null || resource.data.userId == request.auth.uid) &&
        (request.resource.data.userId == request.auth.uid || request.resource.data.userId == null);
    }
    
    // ============================================================
    // 4.🛒 CARTS collection
    //    - Each user can read/write only their own cart document.
    //    - The document ID must match the user’s UID.
    // ============================================================
    match /carts/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
  }
}