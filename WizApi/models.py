from dataclasses import dataclass
from typing import Tuple

from pywizlight import wizlight

del wizlight.__del__  # Fix to avoid an exception on close due to a library bug


@dataclass(frozen=True)
class Light:
    name: str
    ip: str

    def client(self):
        return wizlight(self.ip)


@dataclass(frozen=True)
class Room:
    name: str
    lights: Tuple[Light, ...]


@dataclass(frozen=True)
class Rooms:
    Bedroom: Room
    LivingRoom: Room


ROOMS = Rooms(
    Bedroom=Room(name="Bedroom", lights=(Light(name="Lamp", ip="192.168.0.223"),)),
    LivingRoom=Room(
        name="Living Room",
        lights=(
            Light(name="GUI 1", ip="192.168.0.156"),
            Light(name="GUI 2", ip="192.168.0.28"),
            Light(name="GUI 3", ip="192.168.0.246"),
        ),
    ),
)
