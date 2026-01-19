# Firestore Import (One-Time Seed)

This folder contains a ready-to-import dataset for Firestore.

Steps:
1) Download a Firebase service account JSON:
   - Firebase Console -> Project Settings -> Service Accounts -> Generate new private key.
2) Replace `firestore_import/appConfig.json` with the downloaded file.
3) Run the import:
   - `npx -p node-firestore-import-export firestore-import -a firestore_import/appConfig.json -b firestore_import/backup.json`

Notes:
- The import merges data into Firestore. If you want a clean import, delete the target collections first.
- All date fields are ISO 8601 strings (example: "2026-01-16T10:00:00Z").
- The root object must contain "__collections__".
- Subcollections use the "__collections__" key (see packages/PKG-001 -> scans).
- The app accepts Firestore Timestamp or ISO string for all DateTime fields.
