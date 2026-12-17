# Arsitektur UAS Sesi 2
- Azure VPS: Nginx Gateway HTTPS :443, rate limit 2r/s (429), Basic Auth (/admin, /api/logs/clear, /api/logs/export), inject X-Edge-Token, proxy /api/* -> Jetson Tailscale IP:80.
- Jetson: Nginx LB :80 (Docker network edge-net) -> edge-ai-1 & edge-ai-2 :5000 (non-root appuser, gunicorn).
- SQLite WAL di /srv/uas/data/face_history.db (UID 1000, mode 0770).