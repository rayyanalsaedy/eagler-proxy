FROM python:3.11-alpine
RUN pip install --no-cache-dir websockify
ENV PORT=25577
EXPOSE 25577
CMD ["websockify", "0.0.0.0:25577", "162.55.100.208:24339"]

