# app.py
from flask import Flask, request, jsonify
from flask_cors import CORS
import requests
import os

app = Flask(__name__)
# Em dev: permite qualquer origem. Em produção, restrinja.
CORS(app, resources={r"/directions": {"origins": "*"}, r"/health": {"origins": "*"}})

GOOGLE_API_KEY = os.environ.get("GOOGLE_API_KEY")

@app.route('/health', methods=['GET'])
def health():
    return jsonify({"status": "ok"})

@app.route('/directions', methods=['GET'])
def get_directions():
    origin = request.args.get('origin')
    destination = request.args.get('destination')
    if not origin or not destination:
        return jsonify({"error": "origin and destination are required"}), 400

    if not GOOGLE_API_KEY:
        return jsonify({"error": "server misconfigured: missing GOOGLE_API_KEY"}), 500

    google_url = "https://maps.googleapis.com/maps/api/directions/json"
    params = {
        "origin": origin,
        "destination": destination,
        "key": GOOGLE_API_KEY,
        "mode": "driving"
    }

    try:
        resp = requests.get(google_url, params=params, timeout=10)
    except Exception as e:
        return jsonify({"error": "failed contacting google api", "detail": str(e)}), 502

    try:
        data = resp.json()
    except ValueError:
        return jsonify({"error": "invalid response from google", "status_code": resp.status_code, "text": resp.text}), 502

    # Validação do campo overview_polyline.points
    routes = data.get("routes", [])
    polyline = None
    if routes and "overview_polyline" in routes[0]:
        polyline = routes[0]["overview_polyline"].get("points")
    if not polyline or not isinstance(polyline, str) or len(polyline) < 10:
        return jsonify({"error": "No valid polyline found", "status": "ERROR"}), 400

    # repassa exatamente o JSON do Google (útil pra debug no frontend)
    return jsonify(data), resp.status_code

if __name__ == '__main__':
    host = os.environ.get("HOST", "0.0.0.0")
    port = int(os.environ.get("PORT", 5000))
    app.run(host=host, port=port, debug=True)
