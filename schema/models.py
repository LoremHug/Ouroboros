"""Pydantic models — single source of truth for graph structure."""
from __future__ import annotations
from enum import Enum
from typing import Optional
from pydantic import BaseModel, Field, Field


class Layer(str, Enum):
    """A node's layer is the reading of the step it is."""
    STEP = "step"
    KEY = "key"
    ONE = "one"
    NON_RETURN = "non_return"
    WHOLE = "whole"
    CLOSURE = "closure"
    SAME = "same"
    BOUNDED = "bounded"
    WORDS = "words"
    CLOSING = "closing"


class Node(BaseModel):
    id: str
    title: str = ""
    layer: Layer = Layer.STEP
    anchors: int = 0
    a_infinity: bool = False
    summary: str = ""
    otherwise: str = ""
    content: str = ""
    z_struct: float = 0.0
    z_therm: float = 0.0
    z_hidden: float = 0.0
    level: int = -1
    is_placeholder: bool = False
    aliases: list[str] = Field(default_factory=list)


class Edge(BaseModel):
    source: str
    target: str
    label: str = ""
    justification: str = ""
    why_forced: str = ""


# Layers are written in each node's block ("Layer: ...") by
# scripts/build_graph_from_tex.py; a node without one is read as the step.
LAYER_MAP: dict[str, Layer] = {}


def layer_of(node_id: str) -> Layer:
    return LAYER_MAP.get(node_id, Layer.STEP)
