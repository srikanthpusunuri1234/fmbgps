import socket
import time
import struct

HOST = '127.0.0.1'
PORT = 5027
IMEI = "123456789012345"

HYDERABAD_ROUTE = [
    (17.4435, 78.3772, 40, 45),
    (17.4445, 78.3782, 45, 45),
    (17.4460, 78.3800, 50, 50),
    (17.4480, 78.3815, 30, 45),
    (17.4490, 78.3830, 0,  90)
]

def calc_crc16(data: bytes) -> int:
    crc = 0
    for byte in data:
        crc ^= byte
        for _ in range(8):
            if crc & 1:
                crc = (crc >> 1) ^ 0xA001
            else:
                crc >>= 1
    return crc

def build_codec8_packet(lat, lon, speed, heading):
    lat_int = int(lat * 10000000)
    lon_int = int(lon * 10000000)
    timestamp_ms = int(time.time() * 1000)

    # We added 4 extra 'b's to the format string and four 0s at the end.
    # This represents: EventIO(1), TotalIO(1), N1(1), N2(1), N4(1), N8(1)
    avl_data = struct.pack(
        '>q b i i h h B h b b b b b b',
        timestamp_ms, 0, lon_int, lat_int, 536, heading, 12, speed, 
        0, 0, 0, 0, 0, 0 
    )

    payload = b'\x08\x01' + avl_data + b'\x01'
    return b'\x00\x00\x00\x00' + struct.pack('>I', len(payload)) + payload + struct.pack('>I', calc_crc16(payload))

def simulate_teltonika():
    print("[*] Initiating TCP connection to Traccar...")
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.connect((HOST, PORT))
        if s.send(b'\x00\x0F' + IMEI.encode()) and s.recv(1) != b'\x01':
            print("[!] Handshake rejected.")
            return
        print("[+] Handshake accepted! Starting Hyderabad route transmission...\n")
        for step, (lat, lon, speed, heading) in enumerate(HYDERABAD_ROUTE, start=1):
            s.sendall(build_codec8_packet(lat, lon, speed, heading))
            print(f"[➔] Point {step}: Lat: {lat}, Lon: {lon} | Server ACK: {int.from_bytes(s.recv(4), 'big')} record(s)")
            time.sleep(3)

if __name__ == "__main__":
    simulate_teltonika()
