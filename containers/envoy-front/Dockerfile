FROM envoyproxy/envoy:v1.31-latest

# Copy Envoy configuration
COPY envoy.yaml /etc/envoy/envoy.yaml

# Set permissions
RUN chmod 644 /etc/envoy/envoy.yaml

# Expose Envoy ports
EXPOSE 8080 9901

# Start Envoy
CMD ["/usr/local/bin/envoy", "-c", "/etc/envoy/envoy.yaml"]