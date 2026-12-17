#!/usr/bin/env python3
"""
Configuration automatique de Telegram pour pc_tracker.
Lance ce script, suis les instructions, colle le token.
Le script fait tout le reste automatiquement.
"""
import os
import sys
import time
import urllib.request
import json

CONFIG_PATH = r"C:\ProgramData\pc_tracker\config.txt"
BOT_TOKEN = None


def ask_token():
    """Demande le token du bot a l'utilisateur."""
    print("=" * 60)
    print("  CONFIGURATION TELEGRAM - pc_tracker")
    print("=" * 60)
    print()
    print("ETAPE 1 : Creer le bot via @BotFather")
    print("-" * 40)
    print("1. Ouvre Telegram Desktop")
    print("2. Cherche @BotFather (ou https://t.me/BotFather)")
    print("3. Envoie /newbot")
    print("4. Choisis un nom (ex: PC Tracker)")
    print("5. Choisis un username (ex: monpcbot)")
    print("6. BotFather te donne un token comme :")
    print("   1234567890:AAF-xxxxxxxxxxxxxxxxxxxxx")
    print()
    token = input("Colle le token ici : ").strip()
    if not token or ":" not in token:
        print("[ERREUR] Token invalide.")
        sys.exit(1)
    return token


def get_chat_id(token):
    """Recupere le chat ID via getUpdates (l'utilisateur doit envoyer /start au bot)."""
    print()
    print("ETAPE 2 : Envoyer un message au bot")
    print("-" * 40)
    print("1. Cherche ton bot dans Telegram (le username que tu as choisi)")
    print("2. Envoie-lui /start ou n'importe quel message")
    print("3. Le script va recuperer ton chat ID automatiquement")
    print()
    input("Appuie sur Entree quand tu as envoye le message au bot... ")

    # Attendre et recuperer les updates
    for attempt in range(5):
        url = f"https://api.telegram.org/bot{token}/getUpdates"
        try:
            with urllib.request.urlopen(url, timeout=10) as resp:
                data = json.loads(resp.read().decode("utf-8"))
            if data.get("ok") and data.get("result"):
                # Trouver le chat ID du premier message
                for update in data["result"]:
                    if "message" in update:
                        chat_id = str(update["message"]["chat"]["id"])
                        print(f"[OK] Chat ID trouve : {chat_id}")
                        return chat_id
            print(f"  Tentative {attempt + 1} : pas de message, attente...")
            time.sleep(2)
        except Exception as e:
            print(f"  Erreur : {e}")
            time.sleep(2)

    print("[ERREUR] Chat ID non trouve. Envoie un message au bot et relance.")
    return None


def write_config(token, chat_id):
    """Ecrit le fichier config.txt."""
    os.makedirs(os.path.dirname(CONFIG_PATH), exist_ok=True)
    content = f"telegram_token={token}\ntelegram_chat_id={chat_id}\n"
    with open(CONFIG_PATH, "w", encoding="utf-8") as f:
        f.write(content)
    print(f"[OK] Config ecrite dans {CONFIG_PATH}")


def test_send(token, chat_id):
    """Teste l'envoi d'un message."""
    url = f"https://api.telegram.org/bot{token}/sendMessage"
    data = json.dumps({
        "chat_id": chat_id,
        "text": "[pc_tracker] Configuration reussie ! L'agent est prete."
    }).encode("utf-8")
    req = urllib.request.Request(url, data=data, headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            result = json.loads(resp.read().decode("utf-8"))
            if result.get("ok"):
                print("[OK] Message de test envoye ! Verifie Telegram.")
                return True
            else:
                print(f"[ERREUR] {result.get('description')}")
                return False
    except Exception as e:
        print(f"[ERREUR] {e}")
        return False


def main():
    token = ask_token()
    chat_id = get_chat_id(token)
    if not chat_id:
        sys.exit(1)
    write_config(token, chat_id)
    test_send(token, chat_id)
    print()
    print("=" * 60)
    print("  CONFIGURATION TERMINEE")
    print("=" * 60)
    print(f"  Token   : {token}")
    print(f"  Chat ID : {chat_id}")
    print(f"  Config  : {CONFIG_PATH}")
    print()
    print("L'agent pc_tracker enverra desormais l'URL du tunnel")
    print("sur Telegram a chaque demarrage.")


if __name__ == "__main__":
    main()