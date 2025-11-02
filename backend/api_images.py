"""
API router for image related endpoints
This is a stub implementation that only defines the router.
The actual routes are defined directly in main.py to avoid circular imports.
"""

from fastapi import APIRouter

router = APIRouter(prefix="/api/images", tags=["images"])

# This file exists only to satisfy the import in main.py
# Actual image handling routes are defined in main.py to avoid circular imports