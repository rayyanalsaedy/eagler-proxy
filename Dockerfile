FROM python:3.11-alpine
RUN pip install --no-cache-dir dnspython
COPY proxy.py /proxy.py
CMD ["python3", "/proxy.py"]
