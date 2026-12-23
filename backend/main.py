
import os
from pathlib import Path
from datetime import datetime, timedelta, timezone

import jwt
from jwt.exceptions import InvalidTokenError
from dotenv import load_dotenv

from fastapi import (
    FastAPI,
    Depends,
    HTTPException,
    status,
    UploadFile,
    File
)
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

from pydantic import BaseModel, Field

from sqlalchemy import Column, Integer, String, Float, Boolean
from sqlalchemy.orm import Session
from sqlalchemy.exc import IntegrityError

from pwdlib import PasswordHash

from database import Base, engine, SessionLocal
from assistant_knowledge import get_farming_answer

from admin_routes import router as admin_router, initialize_admin

# ----------------------------------
# 1. Environment and JWT settings
# ----------------------------------

load_dotenv(Path(__file__).resolve().parent / ".env", override=True)

JWT_SECRET_KEY = os.getenv("JWT_SECRET_KEY")
JWT_ALGORITHM = "HS256"

if not JWT_SECRET_KEY:
    raise RuntimeError("JWT_SECRET_KEY is missing from the .env file")

ACCESS_TOKEN_EXPIRE_MINUTES = 60


# ----------------------------------
# 2. Create FarmSetu application
# ----------------------------------

app = FastAPI(
    title="FarmSetu API",
    description="AI-powered Smart Farming Platform",
    version="1.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(admin_router)
initialize_admin()
# ----------------------------------
# 3. Security configuration
# ----------------------------------

password_hasher = PasswordHash.recommended()
bearer_scheme = HTTPBearer()


# ----------------------------------
# 4. Farmer database model
# ----------------------------------

class Farmer(Base):
    __tablename__ = "farmers"

    id = Column(Integer, primary_key=True, index=True)
    full_name = Column(String(100), nullable=False)
    mobile = Column(String(20), unique=True, index=True, nullable=False)
    email = Column(String(255), nullable=True)
    village = Column(String(100), nullable=False)
    district = Column(String(100), nullable=False)
    password_hash = Column(String(255), nullable=False)


Base.metadata.create_all(bind=engine)


# ----------------------------------
# 5. Request models
# ----------------------------------

class FarmerCreate(BaseModel):
    full_name: str = Field(min_length=2, max_length=100)
    mobile: str = Field(min_length=10, max_length=15)
    email: str | None = None
    village: str = Field(min_length=2, max_length=100)
    district: str = Field(min_length=2, max_length=100)
    password: str = Field(min_length=8, max_length=128)


class FarmerLogin(BaseModel):
    mobile: str = Field(min_length=10, max_length=15)
    password: str = Field(min_length=8, max_length=128)


class FarmerUpdate(BaseModel):
    full_name: str | None = Field(default=None, min_length=2, max_length=100)
    email: str | None = None
    village: str | None = Field(default=None, min_length=2, max_length=100)
    district: str | None = Field(default=None, min_length=2, max_length=100)


# ----------------------------------
# 6. Database session
# ----------------------------------

def get_db():
    db = SessionLocal()

    try:
        yield db
    finally:
        db.close()


# ----------------------------------
# 7. JWT token creation
# ----------------------------------

def create_access_token(farmer_id: int):
    expiration = datetime.now(timezone.utc) + timedelta(
        minutes=ACCESS_TOKEN_EXPIRE_MINUTES
    )

    token_data = {
        "sub": str(farmer_id),
        "exp": expiration
    }

    return jwt.encode(
        token_data,
        JWT_SECRET_KEY,
        algorithm=JWT_ALGORITHM
    )


# ----------------------------------
# 8. Verify JWT and identify farmer
# ----------------------------------

def get_current_farmer(
    credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme),
    db: Session = Depends(get_db)
):
    token = credentials.credentials

    try:
        payload = jwt.decode(
            token,
            JWT_SECRET_KEY,
            algorithms=[JWT_ALGORITHM]
        )

        farmer_id = payload.get("sub")

        if farmer_id is None:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Invalid authentication token."
            )

        farmer_id = int(farmer_id)

    except (InvalidTokenError, ValueError, TypeError):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired authentication token."
        )

    farmer = db.query(Farmer).filter(
        Farmer.id == farmer_id
    ).first()

    if not farmer:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Farmer account not found."
        )

    return farmer


# ----------------------------------
# 9. Home API
# ----------------------------------

@app.get("/")
def home():
    return {
        "message": "Welcome to FarmSetu!",
        "project": "AI-Powered Smart Farming Platform",
        "status": "Running"
    }


# ----------------------------------
# 10. Health check API
# ----------------------------------

@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "application": "FarmSetu"
    }


# ----------------------------------
# 11. Farmer registration API
# ----------------------------------

@app.post("/auth/register", status_code=201)
def register_farmer(
    farmer_data: FarmerCreate,
    db: Session = Depends(get_db)
):
    mobile_number = farmer_data.mobile.strip()

    existing_farmer = db.query(Farmer).filter(
        Farmer.mobile == mobile_number
    ).first()

    if existing_farmer:
        raise HTTPException(
            status_code=409,
            detail="This mobile number is already registered."
        )

    new_farmer = Farmer(
        full_name=farmer_data.full_name.strip(),
        mobile=mobile_number,
        email=farmer_data.email,
        village=farmer_data.village.strip(),
        district=farmer_data.district.strip(),
        password_hash=password_hasher.hash(farmer_data.password)
    )

    try:
        db.add(new_farmer)
        db.commit()
        db.refresh(new_farmer)

    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=409,
            detail="This mobile number is already registered."
        )

    return {
        "message": "Farmer registered successfully!",
        "farmer": {
            "id": new_farmer.id,
            "full_name": new_farmer.full_name,
            "mobile": new_farmer.mobile,
            "email": new_farmer.email,
            "village": new_farmer.village,
            "district": new_farmer.district
        }
    }


# ----------------------------------
# 12. Farmer login with JWT
# ----------------------------------

@app.post("/auth/login")
def login_farmer(
    login_data: FarmerLogin,
    db: Session = Depends(get_db)
):
    mobile_number = login_data.mobile.strip()

    farmer = db.query(Farmer).filter(
        Farmer.mobile == mobile_number
    ).first()

    if not farmer or not password_hasher.verify(
        login_data.password,
        farmer.password_hash
    ):
        raise HTTPException(
            status_code=401,
            detail="Incorrect mobile number or password."
        )

    access_token = create_access_token(farmer.id)

    return {
        "message": "Login successful!",
        "access_token": access_token,
        "token_type": "bearer",
        "farmer": {
            "id": farmer.id,
            "full_name": farmer.full_name,
            "mobile": farmer.mobile,
            "email": farmer.email,
            "village": farmer.village,
            "district": farmer.district
        }
    }


# ----------------------------------
# 13. Get logged-in farmer profile
# ----------------------------------

@app.get("/farmers/me")
def get_farmer_profile(
    current_farmer: Farmer = Depends(get_current_farmer)
):
    return {
        "message": "Farmer profile retrieved successfully!",
        "farmer": {
            "id": current_farmer.id,
            "full_name": current_farmer.full_name,
            "mobile": current_farmer.mobile,
            "email": current_farmer.email,
            "village": current_farmer.village,
            "district": current_farmer.district
        }
    }


# ----------------------------------
# 14. Update logged-in farmer profile
# ----------------------------------

@app.patch("/farmers/me")
def update_farmer_profile(
    update_data: FarmerUpdate,
    current_farmer: Farmer = Depends(get_current_farmer),
    db: Session = Depends(get_db)
):
    updates = update_data.model_dump(exclude_unset=True)

    if not updates:
        raise HTTPException(
            status_code=400,
            detail="No profile information provided."
        )

    for field, value in updates.items():
        if isinstance(value, str):
            value = value.strip()

        setattr(current_farmer, field, value)

    try:
        db.commit()
        db.refresh(current_farmer)

    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=400,
            detail="Unable to update farmer profile."
        )

    return {
        "message": "Farmer profile updated successfully!",
        "farmer": {
            "id": current_farmer.id,
            "full_name": current_farmer.full_name,
            "mobile": current_farmer.mobile,
            "email": current_farmer.email,
            "village": current_farmer.village,
            "district": current_farmer.district
        }
    }

# ----------------------------------
# 15. AI crop disease detection
# ----------------------------------


from disease_model import plant_disease_model

UPLOAD_DIR = Path(__file__).resolve().parent / "uploads"
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)

MAX_IMAGE_SIZE = 5 * 1024 * 1024


@app.post("/disease-detection/upload")
async def upload_crop_image(
    image: UploadFile = File(...),
    current_farmer: Farmer = Depends(get_current_farmer),
):
    import uuid

    image_bytes = await image.read()

    if not image_bytes:
        raise HTTPException(
            status_code=400,
            detail="The uploaded image is empty.",
        )

    if len(image_bytes) > MAX_IMAGE_SIZE:
        raise HTTPException(
            status_code=413,
            detail="Image size must not exceed 5 MB.",
        )

    if image_bytes.startswith(b"\xff\xd8\xff"):
        extension = ".jpg"
    elif image_bytes.startswith(b"\x89PNG\r\n\x1a\n"):
        extension = ".png"
    elif (
        len(image_bytes) >= 12
        and image_bytes[:4] == b"RIFF"
        and image_bytes[8:12] == b"WEBP"
    ):
        extension = ".webp"
    else:
        raise HTTPException(
            status_code=415,
            detail="Upload a valid JPEG, PNG or WEBP image.",
        )

    try:
        prediction = plant_disease_model.predict(image_bytes)

    except ValueError as error:
        raise HTTPException(
            status_code=400,
            detail=str(error),
        )

    except Exception:
        raise HTTPException(
            status_code=422,
            detail=(
                "Unable to process this image. "
                "Please try another photograph."
            ),
        )

    saved_filename = (
        f"farmer_{current_farmer.id}_{uuid.uuid4().hex}{extension}"
    )

    saved_path = UPLOAD_DIR / saved_filename
    saved_path.write_bytes(image_bytes)

    return {
        "message": "Image uploaded and analysed successfully.",
        "upload_id": saved_filename,
        "farmer_id": current_farmer.id,
        "analysis_status": prediction["status"],
        "analysis_message": prediction["message"],
        "prediction": prediction["prediction"],
        "confidence": prediction["confidence"],
        "second_prediction": prediction["second_prediction"],
        "second_confidence": prediction["second_confidence"],
        "top_predictions": prediction["top_predictions"],
        "model_name": prediction["model_name"],
        "model_class_count": prediction["model_class_count"],
        "model_notice": prediction["model_notice"],
        "threshold_notice": prediction["threshold_notice"],
    }


# ============================================================
# 16. FARMSETU MARKETPLACE
# ============================================================

class MarketplaceProduct(Base):
    __tablename__ = "marketplace_products"

    id = Column(Integer, primary_key=True, index=True)
    seller_id = Column(Integer, nullable=False, index=True)
    title = Column(String(120), nullable=False)
    category = Column(String(60), nullable=False)
    description = Column(String(1000), nullable=False)
    price = Column(Float, nullable=False)
    unit = Column(String(40), nullable=False)
    quantity = Column(Integer, nullable=False)
    location = Column(String(150), nullable=False)
    is_active = Column(Boolean, default=True, nullable=False)
    created_at = Column(String(40), nullable=False)


class MarketplaceOrder(Base):
    __tablename__ = "marketplace_orders"

    id = Column(Integer, primary_key=True, index=True)
    product_id = Column(Integer, nullable=False)
    buyer_id = Column(Integer, nullable=False, index=True)
    seller_id = Column(Integer, nullable=False, index=True)
    product_title = Column(String(120), nullable=False)
    price_per_unit = Column(Float, nullable=False)
    quantity = Column(Integer, nullable=False)
    total_price = Column(Float, nullable=False)
    status = Column(String(30), default="Placed", nullable=False)
    created_at = Column(String(40), nullable=False)


# Create the new tables without changing existing tables.
Base.metadata.create_all(bind=engine)


class ProductCreate(BaseModel):
    title: str = Field(min_length=2, max_length=120)
    category: str = Field(min_length=2, max_length=60)
    description: str = Field(min_length=5, max_length=1000)
    price: float = Field(gt=0, le=100000000)
    unit: str = Field(min_length=1, max_length=40)
    quantity: int = Field(gt=0, le=1000000)
    location: str = Field(min_length=2, max_length=150)


class OrderCreate(BaseModel):
    product_id: int = Field(gt=0)
    quantity: int = Field(gt=0, le=1000000)


def product_response(product, db):
    seller = db.query(Farmer).filter(
        Farmer.id == product.seller_id
    ).first()

    return {
        "id": product.id,
        "seller_id": product.seller_id,
        "seller_name": seller.full_name if seller else "Farmer",
        "title": product.title,
        "category": product.category,
        "description": product.description,
        "price": product.price,
        "unit": product.unit,
        "quantity": product.quantity,
        "location": product.location,
        "is_active": product.is_active,
        "created_at": product.created_at,
    }


# ------------------------------------------------------------
# GET MARKETPLACE PRODUCTS
# ------------------------------------------------------------

@app.get("/marketplace/products")
def get_marketplace_products(
    search: str = "",
    category: str = "",
    db: Session = Depends(get_db),
    current_farmer: Farmer = Depends(get_current_farmer),
):
    query = db.query(MarketplaceProduct).filter(
        MarketplaceProduct.is_active == True,
        MarketplaceProduct.quantity > 0,
    )

    if search.strip():
        term = f"%{search.strip()}%"
        query = query.filter(
            MarketplaceProduct.title.ilike(term)
            | MarketplaceProduct.description.ilike(term)
            | MarketplaceProduct.location.ilike(term)
        )

    if category.strip() and category.lower() != "all":
        query = query.filter(
            MarketplaceProduct.category == category.strip()
        )

    products = query.order_by(
        MarketplaceProduct.id.desc()
    ).all()

    return {
        "products": [
            product_response(product, db)
            for product in products
        ]
    }


# ------------------------------------------------------------
# CREATE PRODUCT LISTING
# ------------------------------------------------------------

@app.post("/marketplace/products", status_code=201)
def create_marketplace_product(
    product_data: ProductCreate,
    db: Session = Depends(get_db),
    current_farmer: Farmer = Depends(get_current_farmer),
):
    product = MarketplaceProduct(
        seller_id=current_farmer.id,
        title=product_data.title.strip(),
        category=product_data.category.strip(),
        description=product_data.description.strip(),
        price=product_data.price,
        unit=product_data.unit.strip(),
        quantity=product_data.quantity,
        location=product_data.location.strip(),
        is_active=True,
        created_at=datetime.now(timezone.utc).isoformat(),
    )

    db.add(product)
    db.commit()
    db.refresh(product)

    return {
        "message": "Product listed successfully.",
        "product": product_response(product, db),
    }


# ------------------------------------------------------------
# GET MY PRODUCT LISTINGS
# ------------------------------------------------------------

@app.get("/marketplace/my-listings")
def get_my_listings(
    db: Session = Depends(get_db),
    current_farmer: Farmer = Depends(get_current_farmer),
):
    products = db.query(MarketplaceProduct).filter(
        MarketplaceProduct.seller_id == current_farmer.id
    ).order_by(MarketplaceProduct.id.desc()).all()

    return {
        "products": [
            product_response(product, db)
            for product in products
        ]
    }


# ------------------------------------------------------------
# ACTIVATE / DEACTIVATE MY LISTING
# ------------------------------------------------------------

@app.patch("/marketplace/products/{product_id}/availability")
def update_product_availability(
    product_id: int,
    is_active: bool,
    db: Session = Depends(get_db),
    current_farmer: Farmer = Depends(get_current_farmer),
):
    product = db.query(MarketplaceProduct).filter(
        MarketplaceProduct.id == product_id,
        MarketplaceProduct.seller_id == current_farmer.id,
    ).first()

    if not product:
        raise HTTPException(
            status_code=404,
            detail="Your product listing was not found.",
        )

    product.is_active = is_active
    db.commit()
    db.refresh(product)

    return {
        "message": "Listing availability updated.",
        "product": product_response(product, db),
    }


# ------------------------------------------------------------
# PLACE AN ORDER
# ------------------------------------------------------------

@app.post("/marketplace/orders", status_code=201)
def place_marketplace_order(
    order_data: OrderCreate,
    db: Session = Depends(get_db),
    current_farmer: Farmer = Depends(get_current_farmer),
):
    product = db.query(MarketplaceProduct).filter(
        MarketplaceProduct.id == order_data.product_id,
        MarketplaceProduct.is_active == True,
    ).first()

    if not product or product.quantity <= 0:
        raise HTTPException(
            status_code=404,
            detail="This product is currently unavailable.",
        )

    if product.seller_id == current_farmer.id:
        raise HTTPException(
            status_code=400,
            detail="You cannot order your own product.",
        )

    if order_data.quantity > product.quantity:
        raise HTTPException(
            status_code=400,
            detail=f"Only {product.quantity} units are currently available.",
        )

    total = round(product.price * order_data.quantity, 2)

    order = MarketplaceOrder(
        product_id=product.id,
        buyer_id=current_farmer.id,
        seller_id=product.seller_id,
        product_title=product.title,
        price_per_unit=product.price,
        quantity=order_data.quantity,
        total_price=total,
        status="Placed",
        created_at=datetime.now(timezone.utc).isoformat(),
    )

    product.quantity -= order_data.quantity

    if product.quantity == 0:
        product.is_active = False

    try:
        db.add(order)
        db.commit()
        db.refresh(order)
    except Exception:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="Unable to place the order. Please try again.",
        )

    return {
        "message": "Order placed successfully.",
        "order": {
            "id": order.id,
            "product_title": order.product_title,
            "quantity": order.quantity,
            "total_price": order.total_price,
            "status": order.status,
        },
    }


# ------------------------------------------------------------
# GET MY ORDERS
# ------------------------------------------------------------

@app.get("/marketplace/my-orders")
def get_my_orders(
    db: Session = Depends(get_db),
    current_farmer: Farmer = Depends(get_current_farmer),
):
    orders = db.query(MarketplaceOrder).filter(
        MarketplaceOrder.buyer_id == current_farmer.id
    ).order_by(MarketplaceOrder.id.desc()).all()

    return {
        "orders": [
            {
                "id": order.id,
                "product_title": order.product_title,
                "price_per_unit": order.price_per_unit,
                "quantity": order.quantity,
                "total_price": order.total_price,
                "status": order.status,
                "created_at": order.created_at,
            }
            for order in orders
        ]
    }

# ============================================================
# 17. FARMSETU AI FARMING ASSISTANT
# ============================================================

class AssistantChatRequest(BaseModel):
    question: str = Field(min_length=2, max_length=1000)


@app.post("/assistant/chat")
def assistant_chat(
    chat_data: AssistantChatRequest,
    current_farmer: Farmer = Depends(get_current_farmer),
):
    result = get_farming_answer(chat_data.question)

    return {
        "message": "Assistant response generated successfully.",
        "farmer_id": current_farmer.id,
        "question": chat_data.question,
        "category": result["category"],
        "answer": result["answer"],
        "source": result["source"],
    }


'''
@app.get("/")
This tells FastAPI:
"When someone sends a GET request to the home address /, execute the function below."
A GET request is commonly used to retrieve information


@app.get("/health")
This checks whether our application is running.
Later, we can use this endpoint to check the backend's availability.
'''
