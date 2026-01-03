# Security & Privacy Rules

## Data Classification

### Highly Sensitive (Encrypt + Secure Storage)
- **Audio recordings**: User's voice recitation
- **User credentials**: OAuth tokens, API keys
- **Personal progress data**: Listening history, memorization stats

### Sensitive (Secure Storage)
- **Chunk selections**: What user is memorizing
- **Settings**: User preferences
- **Device IDs**: For sync purposes

### Public (No Special Protection)
- **Quran text**: Public domain
- **App metadata**: Version, device info

## Encryption Requirements

### At Rest (Local Storage)
```dart
// Use flutter_secure_storage for sensitive data
final storage = FlutterSecureStorage();

// Store OAuth tokens
await storage.write(
  key: 'google_oauth_token',
  value: token,
  // iOS: Keychain with kSecAttrAccessibleWhenUnlocked
  // Android: EncryptedSharedPreferences
);

// Store audio file paths (encrypted on device)
// Actual audio files should be in app's private directory
// Android: context.filesDir
// iOS: FileManager.default.urls(for: .documentDirectory)
```

### In Transit (Network)
- ✅ HTTPS only (no HTTP)
- ✅ Certificate pinning for API calls
- ✅ Signed URLs with expiration for cloud storage
- ❌ NEVER send sensitive data in URL params

```dart
final dio = Dio();
dio.interceptors.add(InterceptorsWrapper(
  onRequest: (options, handler) {
    // Force HTTPS
    if (!options.uri.scheme.startsWith('https')) {
      throw Exception('HTTP not allowed');
    }
    // Add auth header
    options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  },
));
```

## Authentication

### Google OAuth 2.0 Implementation
```dart
// Use google_sign_in package
final GoogleSignIn _googleSignIn = GoogleSignIn(
  scopes: [
    'email',
    'profile',
  ],
);

Future<GoogleSignInAccount?> signIn() async {
  try {
    return await _googleSignIn.signIn();
  } catch (error) {
    // Handle error
    return null;
  }
}

// Store tokens securely
final GoogleSignInAuthentication auth = 
    await account.authentication;
await secureStorage.write(
  key: 'id_token',
  value: auth.idToken,
);
```

### JWT Token Management
```dart
class TokenManager {
  // Refresh before expiration
  Future<String> getValidToken() async {
    final token = await secureStorage.read(key: 'access_token');
    final expiresAt = await secureStorage.read(key: 'expires_at');
    
    if (DateTime.now().isAfter(DateTime.parse(expiresAt!))) {
      // Refresh token
      return await refreshToken();
    }
    return token!;
  }
}
```

## Audio Recording Security

### File Storage
```dart
// Store in app's private directory (not accessible to other apps)
Future<String> getRecordingDirectory() async {
  final directory = await getApplicationDocumentsDirectory();
  final recordingsDir = Directory('${directory.path}/recordings');
  if (!await recordingsDir.exists()) {
    await recordingsDir.create(recursive: true);
  }
  return recordingsDir.path;
}

// File names should be non-guessable (use UUIDs)
final filename = '${Uuid().v4()}.aac';
```

### Permissions
```dart
// Request microphone permission
final status = await Permission.microphone.request();
if (status.isDenied) {
  // Handle denial
}

// Check before every recording
if (!await Permission.microphone.isGranted) {
  throw PermissionException('Microphone access required');
}
```

## Backend Security

### API Authentication
```python
# FastAPI - JWT verification
from fastapi import Depends, HTTPException
from fastapi.security import HTTPBearer

security = HTTPBearer()

async def verify_token(credentials: HTTPAuthorizationCredentials = Depends(security)):
    token = credentials.credentials
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=["HS256"])
        return payload
    except jwt.InvalidTokenError:
        raise HTTPException(status_code=401, detail="Invalid token")
```

### Input Validation
```python
from pydantic import BaseModel, Field, validator

class RecordingUpload(BaseModel):
    chunk_id: str = Field(..., min_length=36, max_length=36)  # UUID
    duration: float = Field(..., gt=0, lt=3600)  # Max 1 hour
    
    @validator('chunk_id')
    def validate_uuid(cls, v):
        try:
            uuid.UUID(v)
        except ValueError:
            raise ValueError('Invalid UUID')
        return v
```

### File Upload Security
```python
# Limit file size
MAX_FILE_SIZE = 50 * 1024 * 1024  # 50MB

# Validate content type
ALLOWED_AUDIO_TYPES = {'audio/aac', 'audio/m4a', 'audio/mpeg'}

async def upload_recording(file: UploadFile):
    # Check content type
    if file.content_type not in ALLOWED_AUDIO_TYPES:
        raise HTTPException(400, "Invalid file type")
    
    # Check file size
    contents = await file.read()
    if len(contents) > MAX_FILE_SIZE:
        raise HTTPException(413, "File too large")
    
    # Scan for malware (if applicable)
    # Save with non-guessable name
    filename = f"{uuid.uuid4()}.aac"
```

## Cloud Storage Security

### Signed URLs (S3/GCS)
```python
from google.cloud import storage

def generate_signed_url(blob_name: str, expiration: int = 3600):
    """Generate a signed URL with expiration."""
    client = storage.Client()
    bucket = client.bucket('quran-recordings')
    blob = bucket.blob(blob_name)
    
    url = blob.generate_signed_url(
        version="v4",
        expiration=timedelta(seconds=expiration),
        method="GET",
    )
    return url
```

### Access Control
- User recordings: Private (user-only access)
- Shared recordings: Generate unique share link with expiration
- Never expose direct bucket URLs

## Logging & Monitoring

### What to Log
✅ Authentication attempts (success/failure)
✅ API errors
✅ Upload/download events (metadata only)

### What NOT to Log
❌ Passwords or tokens
❌ Audio file contents
❌ Personal information
❌ Full request/response bodies with sensitive data

```dart
// Good logging
logger.info('Recording uploaded', {
  'user_id': userId,
  'file_size': fileSize,
  'duration': duration,
});

// BAD logging
logger.debug('Token: $authToken');  // NEVER!
logger.debug('Recording data: $audioData');  // NEVER!
```

## GDPR Compliance

### User Data Rights
**Right to Access**: Provide all user data on request
```python
@app.get("/user/data")
async def export_user_data(user_id: str = Depends(verify_token)):
    # Return JSON with all user data
    return {
        "profile": get_user_profile(user_id),
        "recordings": get_user_recordings(user_id),
        "progress": get_user_progress(user_id),
    }
```

**Right to Deletion**: Delete all user data
```python
@app.delete("/user/account")
async def delete_user_account(user_id: str = Depends(verify_token)):
    # Delete from database
    db.delete_user(user_id)
    # Delete recordings from storage
    storage.delete_user_recordings(user_id)
    # Revoke tokens
    revoke_user_tokens(user_id)
```

### Data Retention
- Active users: Retain indefinitely
- Inactive users (1 year): Notify before deletion
- Deleted users: Purge within 30 days

## Common Vulnerabilities to Avoid

### ❌ SQL Injection
```python
# BAD
query = f"SELECT * FROM users WHERE id = {user_id}"

# GOOD
query = "SELECT * FROM users WHERE id = ?"
db.execute(query, (user_id,))
```

### ❌ Path Traversal
```python
# BAD
file_path = f"/recordings/{filename}"

# GOOD
from pathlib import Path
base_dir = Path("/recordings")
file_path = (base_dir / filename).resolve()
if not file_path.is_relative_to(base_dir):
    raise ValueError("Invalid path")
```

### ❌ CSRF (For Web)
```dart
// Use double-submit cookie pattern
dio.interceptors.add(CsrfInterceptor());
```

## Cultural Sensitivity

### Quran Content
- ✅ Treat Quranic text with respect
- ✅ Proper Arabic text rendering (RTL, diacritics)
- ✅ Accurate translations (if provided)
- ❌ NO advertising on Quran text pages
- ❌ NO inappropriate content near Quranic text

### User Recordings
- User's recitation is personal/religious practice
- Handle with appropriate reverence
- Secure deletion when requested (no backups)

## Security Checklist

Before Release:
- [ ] All sensitive data encrypted at rest
- [ ] HTTPS only (no HTTP fallback)
- [ ] OAuth tokens in secure storage
- [ ] Input validation on all API endpoints
- [ ] File upload size/type restrictions
- [ ] Signed URLs with expiration for cloud storage
- [ ] No sensitive data in logs
- [ ] GDPR compliance (data export/deletion)
- [ ] Permissions requested with context
- [ ] Certificate pinning for API calls

---

**Remember**: Security is not optional. Recordings contain user's voice - treat as highly sensitive personal data!
