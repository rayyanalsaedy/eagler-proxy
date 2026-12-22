FROM python:3.11-alpine
RUN apk add --no-cache socat && pip install --no-cache-dir dnspython
CMD ["python3", "-c", "import os, socket, subprocess, dns.resolver\ndef srv():\n a = dns.resolver.resolve('_minecraft._tcp.8b9b.falixsrv.me', 'SRV')[0]\n return str(a.target).rstrip('.'), str(a.port)\np_in = int(os.environ.get('PORT', 10000))\ns = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1); s.bind(('0.0.0.0', p_in)); s.listen(50)\nwhile True:\n c, _ = s.accept(); h, p = srv()\n subprocess.Popen(['socat', f'FD:{c.fileno()}', f'TCP:{h}:{p}'], close_fds=False); c.close()"]
