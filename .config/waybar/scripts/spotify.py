#!/usr/bin/env python3
import sys
import subprocess
import json
import argparse
import signal
import time

def handle_metadata():
    cmd = ["playerctl", "-p", "spotify", "metadata", "--format", "{{status}}::{{artist}}::{{title}}", "-F"]
    
    while True:
        try:
            process = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
            
            for line in process.stdout:
                try:
                    parts = line.strip().split("::")
                    if len(parts) >= 3:
                        status, artist, title = parts[0], parts[1], parts[2]
                        # Use HTML escape if needed, but simple text is usually fine
                        text = f"  {artist} - {title}"
                        output = {
                            "text": text,
                            "tooltip": f"{status}: {artist} - {title}",
                            "class": status.lower(),
                            "alt": status.lower()
                        }
                        print(json.dumps(output))
                        sys.stdout.flush()
                except Exception:
                    pass
            
            process.wait()
        except Exception:
            pass
        
        # If process exits, clear the display or show placeholder
        print(json.dumps({"text": " Spotify", "class": "stopped", "alt": "stopped"}))
        sys.stdout.flush()
        time.sleep(5)

def handle_status():
    cmd = ["playerctl", "-p", "spotify", "status", "-F"]
    
    while True:
        try:
            process = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
            
            for line in process.stdout:
                status = line.strip()
                if status == "Playing":
                    icon = ""
                else:
                    icon = ""
                
                output = {
                    "text": icon,
                    "tooltip": status,
                    "class": status.lower(),
                    "alt": status.lower()
                }
                print(json.dumps(output))
                sys.stdout.flush()
            
            process.wait()
        except Exception:
            pass
            
        print(json.dumps({"text": "", "class": "stopped", "alt": "stopped"}))
        sys.stdout.flush()
        time.sleep(5)

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--type", choices=["metadata", "status"], required=True)
    args = parser.parse_args()

    # Handle SIGINT to exit cleanly
    signal.signal(signal.SIGINT, signal.SIG_DFL)

    if args.type == "metadata":
        handle_metadata()
    elif args.type == "status":
        handle_status()

if __name__ == "__main__":
    main()
