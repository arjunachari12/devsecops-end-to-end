from flask import Flask, jsonify, request
import os

# Hardcoded secret (intentional for Gitleaks demo)
API_KEY = "supersecret123!"  # ✖️ Intentionally hardcoded secret — students should use Key Vault or GitHub Secrets

# Note: The following eval usage is intentionally insecure for Semgrep/CodeQL demo.
# DO NOT copy this pattern into production code.

app = Flask(__name__)

@app.route("/")
def index():
    # Demonstrates an insecure pattern: using eval on untrusted input
    user_input = request.args.get("name")
    if user_input:
        try:
            # insecure: arbitrary code execution if user controls input
            result = eval(user_input)  # detected by Semgrep/CodeQL
            return f"Hello DevSecOps, eval result: {result}"
        except Exception:
            # swallow errors to simplify demo
            pass
    return "Hello DevSecOps"

@app.route("/health")
def health():
    return jsonify(status="ok")

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", 8080)))
