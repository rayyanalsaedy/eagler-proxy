import os, socket, threading, dns.resolver

def get_target():
    ans = dns.resolver.resolve('_minecraft._tcp.8b9b.falixsrv.me', 'SRV')[0]
    return str(ans.target).rstrip('.'), int(ans.port)

def pipe(src, dst):
    try:
        while True:
            data = src.recv(8192)
            if not data:
                break
            dst.sendall(data)
    except Exception:
        pass
    finally:
        src.close()
        dst.close()

def handle(client):
    try:
        host, port = get_target()
        print(f"Forwarding to {host}:{port}", flush=True)
        remote = socket.create_connection((host, port), timeout=10)
        threading.Thread(target=pipe, args=(client, remote), daemon=True).start()
        threading.Thread(target=pipe, args=(remote, client), daemon=True).start()
    except Exception as e:
        print(f"Target error: {e}", flush=True)
        client.close()

port = int(os.environ.get("PORT", 10000))
srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("0.0.0.0", port))
srv.listen(100)
print(f"Listening on {port}", flush=True)

while True:
    c, _ = srv.accept()
    threading.Thread(target=handle, args=(c,), daemon=True).start()
