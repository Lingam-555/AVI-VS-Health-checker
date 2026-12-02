import sys, urllib.request, urllib.error
try:
    urllib.request.urlopen("http://127.0.0.1:8000/vs_pages", timeout=5)
    sys.exit(1)
except urllib.error.HTTPError as e: 
    sys.exit(0 if e.code == 401 else 1);
except Exception:
    sys.exit(1)