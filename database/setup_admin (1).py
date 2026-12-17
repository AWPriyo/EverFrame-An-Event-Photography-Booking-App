"""Assign an administrator claim to an EXISTING Firebase user (local owner tool).

Run locally; keep the private key outside the app and never commit it.
"""
import argparse
import firebase_admin
from firebase_admin import auth, credentials


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--key", required=True, help="Local service account key path")
    parser.add_argument("--email", required=True, help="Existing administrator email")
    args = parser.parse_args()
    app = firebase_admin.initialize_app(credentials.Certificate(args.key),
                                       {"projectId": "everframe-c412f"})
    user = auth.get_user_by_email(args.email.strip(), app=app)
    if user.disabled:
        raise SystemExit("The selected authentication account is disabled.")
    print(f"Project: everframe-c412f\nEmail: {user.email}\nUID: {user.uid}")
    if input("Type GRANT to authorize this account as administrator: ") != "GRANT":
        raise SystemExit("Cancelled; no account changes made.")
    claims = dict(user.custom_claims or {})
    claims["admin"] = True
    auth.set_custom_user_claims(user.uid, claims, app=app)
    print("Administrator claim assigned. Sign out and sign in again.")


if __name__ == "__main__":
    main()
