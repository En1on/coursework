#!/usr/bin/env python3
"""Diagnostic reply endpoint for an isolated teaching network, not a web server.

Run as an unprivileged user on the prepared EXT-SVC node. The server sends a
fixed marker, logs the peer address, and closes the connection. No commands,
files, authentication data, or client-supplied payloads are interpreted.
"""
from __future__ import annotations
import argparse
import logging
import socketserver

class Reply(socketserver.BaseRequestHandler):
    def handle(self) -> None:
        self.request.settimeout(3)
        logging.info('Connection from %s:%s', *self.client_address)
        try:
            self.request.sendall(b'COURSE EXTERNAL RESOURCE\n')
        except OSError as exc:
            logging.warning('Reply failed: %s', exc)

class Server(socketserver.TCPServer):
    allow_reuse_address = True


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--bind', default='198.51.100.10')
    parser.add_argument('--port', type=int, default=9000)
    args = parser.parse_args()
    if not 1024 <= args.port <= 65535:
        parser.error('Use an unprivileged TCP port from 1024 to 65535.')
    logging.basicConfig(level=logging.INFO, format='%(asctime)s %(message)s')
    try:
        with Server((args.bind, args.port), Reply) as server:
            logging.info('Listening on %s:%s; isolated laboratory only.', args.bind, args.port)
            server.serve_forever()
    except KeyboardInterrupt:
        logging.info('Stopped.')
    except OSError as exc:
        parser.exit(1, f'Cannot start the endpoint: {exc}\n')

if __name__ == '__main__':
    main()
