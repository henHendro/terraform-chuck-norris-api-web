import urllib.request
import urllib.error
import json
from http.server import HTTPServer, BaseHTTPRequestHandler

CHUCK_API_URL = "https://api.chucknorris.io/jokes/random"

HTML_TEMPLATE = """<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chuck Norris Jokes</title>
    <style>
        * {{ box-sizing: border-box; margin: 0; padding: 0; }}
        body {{
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 50%, #0f3460 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }}
        .container {{
            background: rgba(255, 255, 255, 0.05);
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 20px;
            padding: 50px 40px;
            max-width: 700px;
            width: 100%;
            text-align: center;
            box-shadow: 0 25px 50px rgba(0,0,0,0.5);
        }}
        .logo {{ font-size: 64px; margin-bottom: 10px; }}
        h1 {{
            color: #e94560;
            font-size: 2rem;
            margin-bottom: 8px;
            text-transform: uppercase;
            letter-spacing: 3px;
        }}
        .subtitle {{
            color: rgba(255,255,255,0.4);
            font-size: 0.85rem;
            margin-bottom: 40px;
            letter-spacing: 1px;
        }}
        .joke-card {{
            background: rgba(233, 69, 96, 0.1);
            border: 1px solid rgba(233, 69, 96, 0.3);
            border-radius: 12px;
            padding: 30px;
            margin: 20px 0;
        }}
        .joke-text {{
            color: #f0f0f0;
            font-size: 1.2rem;
            line-height: 1.7;
            font-style: italic;
        }}
        .joke-meta {{
            margin-top: 20px;
            color: rgba(255,255,255,0.3);
            font-size: 0.75rem;
        }}
        .refresh-btn {{
            display: inline-block;
            margin-top: 30px;
            padding: 14px 40px;
            background: linear-gradient(135deg, #e94560, #c62a47);
            color: white;
            text-decoration: none;
            border-radius: 50px;
            font-weight: 600;
            font-size: 0.95rem;
            letter-spacing: 1px;
            transition: all 0.3s ease;
            text-transform: uppercase;
        }}
        .refresh-btn:hover {{
            transform: translateY(-2px);
            box-shadow: 0 10px 30px rgba(233,69,96,0.4);
        }}
        .error {{
            color: #ff6b6b;
            font-size: 1rem;
            padding: 20px;
        }}
        footer {{
            margin-top: 40px;
            color: rgba(255,255,255,0.2);
            font-size: 0.75rem;
        }}
    </style>
</head>
<body>
    <div class="container">
        <div class="logo">🤜</div>
        <h1>Chuck Norris</h1>
        <p class="subtitle">Daily Dose of Facts</p>
        {content}
        <a href="/" class="refresh-btn">⚡ Another Joke</a>
        <footer>Powered by api.chucknorris.io · Served via NGINX + Python</footer>
    </div>
</body>
</html>"""


def fetch_joke():
    try:
        req = urllib.request.Request(
            CHUCK_API_URL,
            headers={"User-Agent": "ChuckNorrisApp/1.0"}
        )
        with urllib.request.urlopen(req, timeout=5) as response:
            data = json.loads(response.read().decode("utf-8"))
            return data.get("value", "Chuck Norris doesn't do jokes. This is a warning."), data.get("id", "unknown")
    except urllib.error.URLError as e:
        return None, None
    except Exception as e:
        return None, None


class JokeHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path not in ("/", "/favicon.ico"):
            self.send_response(404)
            self.end_headers()
            return

        if self.path == "/favicon.ico":
            self.send_response(204)
            self.end_headers()
            return

        joke, joke_id = fetch_joke()

        if joke:
            content = f"""
            <div class="joke-card">
                <p class="joke-text">"{joke}"</p>
                <p class="joke-meta">ID: {joke_id}</p>
            </div>"""
        else:
            content = '<div class="joke-card"><p class="error">⚠️ Could not fetch a joke right now. Chuck Norris may be blocking the connection.</p></div>'

        html = HTML_TEMPLATE.format(content=content)

        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(html.encode("utf-8"))))
        self.end_headers()
        self.wfile.write(html.encode("utf-8"))

    def log_message(self, format, *args):
        print(f"[APP] {self.address_string()} - {format % args}")


if __name__ == "__main__":
    server = HTTPServer(("0.0.0.0", 8080), JokeHandler)
    print("[APP] Chuck Norris Joke Server running on port 8080")
    server.serve_forever()
