import asyncio

from models import ROOMS
from fastapi import FastAPI

app = FastAPI()


@app.get("/")
async def root():
    bedroom_light = ROOMS.Bedroom.lights[0].client()
    await bedroom_light.turn_on()
    await asyncio.sleep(2)
    await bedroom_light.turn_off()
