rules_version = '2';

service firebase.storage {
  match /b/{bucket}/o {
    
    // ============================================================
    // 🖼️ PROFILE IMAGES
    //    - Each user can upload / read / delete images only in their own folder.
    //    - The folder name ({userId}) must match the authenticated user’s UID.
    // ============================================================
    match /profile_images/{userId}/{allPaths=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
  }
}