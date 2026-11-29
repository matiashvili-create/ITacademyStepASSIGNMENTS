
import asyncio
import websockets

clients = {}


async def broadcast(message, sender=None):
    disconnected = []

    for websocket in list(clients.keys()):
        try:
            await websocket.send(message)
        except websockets.exceptions.ConnectionClosed:
            disconnected.append(websocket)

    for websocket in disconnected:
        clients.pop(websocket, None)


async def handle_client(websocket):
    username = None

    try:
        username = await websocket.recv()
        clients[websocket] = username

        print(f"{username} joined the chat")

        await broadcast(f"{username} joined the chat")

        async for message in websocket:

            if message.startswith("/echo "):
                text = message[6:]
                await websocket.send(text.upper())

            elif message == "/users":
                users = ", ".join(clients.values())
                await websocket.send(f"Online users: {users}")

            else:
                await broadcast(f"[{username}]: {message}")

    except websockets.exceptions.ConnectionClosed:
        print(f"{username} disconnected")

    finally:
        if websocket in clients:
            del clients[websocket]

            if username:
                await broadcast(f"{username} left the chat")

            print(f"{username} left the chat")


async def main():
    async with websockets.serve(handle_client, "localhost", 8765):
        print("Server started...")
        await asyncio.Future()


asyncio.run(main())
