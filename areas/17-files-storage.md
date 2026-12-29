---
area: 17
title: Files and storage
model: sonnet
double_check: false
quick_mode: false
---
# 17 — Files and storage

## Purpose
Verifies how files enter, live in and leave the app: upload validation, naming, serving, access control, signed URLs, deletion and risky processing. Upload and storage features are a classic path to stored XSS, data exposure, disk or bill exhaustion and server-side code execution.

## Where to look
- Upload endpoints, form handlers, multipart/body parsers and direct-to-storage upload code
- Storage configuration: buckets, policies, CORS, ACLs (Supabase Storage, S3, GCS, Firebase Storage, Cloudinary, UploadThing)
- Code that builds file paths or reads/writes the file system
- Download, preview and image-processing endpoints
- Signed-URL generation code
- Delete flows for records that own files

## Checks
- [ ] C-17-01 Is upload type checking done on the server; does it look at the extension or at the content
- [ ] C-17-02 Size, count and per-user total quota
- [ ] C-17-03 Does the file name/path come from the user; overwriting, path traversal
- [ ] C-17-04 Can HTML/SVG/JS be uploaded and served from the same domain (stored XSS)
- [ ] C-17-05 Are private files served at public URLs; are the URLs guessable
- [ ] C-17-06 Lifetime and scope of signed URLs
- [ ] C-17-07 Policy for direct client uploads (who, where, how much)
- [ ] C-17-08 Is image metadata (location) stripped
- [ ] C-17-09 When a record is deleted, is the file deleted too (orphaned files)
- [ ] C-17-10 Risky operations such as archive extraction, image processing and PDF parsing
- [ ] C-17-11 Authorization check and `Content-Disposition` on the download endpoint
- [ ] C-17-12 Malware scanning, or at least a type allowlist
- [ ] C-17-13 Can an upload overwrite or replace another user's file by choosing the same key, or can a user list or enumerate a whole bucket/prefix
- [ ] C-17-14 Do storage policies (bucket public flag, RLS on storage objects, CORS `*`, ACLs) match what the app intends, and are they configured in code or only in a dashboard (ask the user)
- [ ] C-17-15 Is the content type stored and served as detected and safe (`X-Content-Type-Options: nosniff`), rather than trusting the client-supplied `Content-Type`
- [ ] C-17-16 Does the app fetch a file or image from a user-supplied URL (avatar by URL, link preview, import by URL), allowing server-side request forgery to internal addresses or cloud metadata endpoints
- [ ] C-17-17 Are temporary files, upload chunks and exports written to a shared or predictable location and cleaned up (disk exhaustion, cross-request leakage in serverless `/tmp`)
- [ ] C-17-18 Do uploads work with files real devices produce: HEIC/HEIF photos from iPhones, very large camera images, EXIF rotation, names with spaces or non-Latin letters, an empty MIME type; is an unsupported file refused with a clear message instead of a broken image or silent failure

## Suspicious patterns
- `\b(multer|formidable|busboy|multipart|FormData|UploadFile|upload(Thing|thing)|createUploadthing)\b`
- `\b(file|files|upload)[A-Za-z_]*\.(name|originalname|filename|mimetype|type)\b`
- `path\.(join|resolve)\([^)]*(req|body|query|params|filename|file\.name)`
- `\b(createReadStream|readFile|writeFile|createWriteStream|sendFile|send_file|open)\([^)]*(req|body|query|params|filename)`
- `\b(createSignedUrl|getSignedUrl|generate_presigned_url|presigned|expiresIn|expires_in)\b`
- `\b(ACL|acl)\s*[:=]\s*['"]public-read`
- `\b(getPublicUrl|public:\s*true|publicRead|allUsers)\b`
- `\b(unzip|extractall|tar\.extract|AdmZip|decompress|sharp\(|ImageMagick|ffmpeg|pdf-parse|pdfjs)`
- `image/svg\+xml|\.svg\b`
- `Content-Disposition`
- `accept\s*=\s*\{?['"][^'"]*image|image/(jpeg|jpg|png|webp|heic|heif)`

## Live checks
- On the confirmed site address, request one sample uploaded-file URL found in the code or page without credentials and record whether it is publicly readable (GET only, once)
- Static only: note whether file keys/URLs are sequential or guessable; never request another user's resource.

## Not a finding
- Public bucket or public URLs for assets that are public by design (site images, public avatars, marketing files)
- SVG upload where the file is sanitized or served from a separate sandbox domain with `Content-Disposition: attachment` or an image-only `Content-Type`
- Client-side type checks that are also enforced on the server
- Long-lived URLs for non-sensitive public files
- Generated random (UUID/long random) object keys on files that also require an authorization check
- Files left without a database record when a scheduled job that you have read deletes them (at most info: the window until the job runs)
