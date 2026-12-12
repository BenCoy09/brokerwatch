import os, time
from flask import Flask, request, render_template
from checks import run_all_checks, get_grade

app = Flask(__name__)
STYLE_PATH = os.path.join(app.static_folder, "style.css")

def style_version():
    try:
        return int(os.path.getmtime(STYLE_PATH))
    except OSError:
        return int(time.time())

@app.route("/")
def landing():
    return render_template("landing.html", v=style_version())

@app.route("/app", methods=["GET", "POST"])
def app_page():
    results = None
    grade = None
    host = None
    port = None

    demo = request.args.get("demo")
    if demo == "vuln":
        host, port = "127.0.0.1", 1884
    elif demo == "secure":
        host, port = "127.0.0.1", 1889

    if request.method == "POST":
        host = request.form.get("host", "127.0.0.1")
        port_raw = request.form.get("port", "")
        try:
            port = int(port_raw)
        except ValueError:
            return render_template("app.html", results=[{"name": "Input", "result": "ERROR", "evidence": "Port must be a number"}], grade=None, host=host, port=port_raw, v=style_version())

    if host and port:
        results = run_all_checks(host, port)
        grade = get_grade(results)

    return render_template("app.html", results=results, grade=grade, host=host or "127.0.0.1", port=port or "", v=style_version())

@app.errorhandler(404)
def not_found(e):
    return render_template("404.html", v=style_version()), 404

if __name__ == "__main__":
    port = int(os.environ.get("PORT", 5000))
    app.run(host="0.0.0.0", port=port, debug=False)
