
import os
from pathlib import Path
from datetime import datetime, timedelta, timezone

import jwt
from dotenv import load_dotenv
from jwt.exceptions import InvalidTokenError
from pwdlib import PasswordHash

from fastapi import APIRouter, Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from pydantic import BaseModel, Field
from sqlalchemy import Column, Integer, String, Float, Boolean
from sqlalchemy.orm import Session

from database import Base, SessionLocal, engine

router = APIRouter(prefix="/admin", tags=["Admin"])

password_hasher = PasswordHash.recommended()
security = HTTPBearer()

load_dotenv(
    Path(__file__).resolve().parent / ".env",
    override=True
)

JWT_SECRET_KEY = os.getenv("JWT_SECRET_KEY")
JWT_ALGORITHM = "HS256"

if not JWT_SECRET_KEY:
    raise RuntimeError(
        "JWT_SECRET_KEY is missing from backend .env file."
    )


class Admin(Base):
    __tablename__ = "admins"

    id = Column(Integer, primary_key=True, index=True)
    username = Column(String(100), unique=True, nullable=False)
    password_hash = Column(String(255), nullable=False)


class AdminContent(Base):
    __tablename__ = "admin_content"

    id = Column(Integer, primary_key=True, index=True)
    category = Column(String(40), nullable=False, index=True)
    name = Column(String(150), nullable=False)
    description = Column(String(1500), default="")
    details = Column(String(1500), default="")
    price = Column(Float, nullable=True)
    location = Column(String(150), default="")
    is_active = Column(Boolean, default=True, nullable=False)
    created_at = Column(String(40), nullable=False)


class AdminLogin(BaseModel):
    username: str
    password: str


class ContentCreate(BaseModel):
    name: str = Field(min_length=2, max_length=150)
    description: str = Field(default="", max_length=1500)
    details: str = Field(default="", max_length=1500)
    price: float | None = Field(default=None, ge=0)
    location: str = Field(default="", max_length=150)
    is_active: bool = True


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def create_admin_token(admin_id: int):
    expiry = datetime.now(timezone.utc) + timedelta(hours=8)
    return jwt.encode(
        {
            "sub": str(admin_id),
            "role": "admin",
            "exp": expiry,
        },
        JWT_SECRET_KEY,
        algorithm=JWT_ALGORITHM,
    )


def get_current_admin(
    credentials: HTTPAuthorizationCredentials = Depends(security),
    db: Session = Depends(get_db),
):
    try:
        payload = jwt.decode(
            credentials.credentials,
            JWT_SECRET_KEY,
            algorithms=[JWT_ALGORITHM],
        )

        if payload.get("role") != "admin":
            raise HTTPException(status_code=403, detail="Admin access required.")

        admin_id = int(payload["sub"])

    except (InvalidTokenError, ValueError, TypeError, KeyError):
        raise HTTPException(status_code=401, detail="Invalid or expired admin token.")

    admin = db.query(Admin).filter(Admin.id == admin_id).first()

    if not admin:
        raise HTTPException(status_code=401, detail="Admin account not found.")

    return admin


def initialize_admin():
    Base.metadata.create_all(bind=engine)

    username = os.getenv("ADMIN_USERNAME", "").strip()
    password = os.getenv("ADMIN_PASSWORD", "")

    if not username or len(password) < 12:
        print(
            "FarmSetu Admin: Set ADMIN_USERNAME and "
            "ADMIN_PASSWORD (minimum 12 characters) in .env."
        )
        return

    db = SessionLocal()
    try:
        admin = db.query(Admin).filter(Admin.username == username).first()

        if not admin:
            admin = Admin(
                username=username,
                password_hash=password_hasher.hash(password),
            )
            db.add(admin)
            db.commit()
            print("FarmSetu Admin account created.")
        elif not password_hasher.verify(
            password, admin.password_hash
        ):
            admin.password_hash = password_hasher.hash(password)
            db.commit()
            print("FarmSetu Admin password synchronized with .env.")
        else:
            print("FarmSetu Admin account is ready.")
    finally:
        db.close()


@router.post("/auth/login")
def admin_login(data: AdminLogin, db: Session = Depends(get_db)):
    admin = db.query(Admin).filter(
        Admin.username == data.username.strip()
    ).first()

    if not admin or not password_hasher.verify(
        data.password, admin.password_hash
    ):
        raise HTTPException(status_code=401, detail="Invalid administrator credentials.")

    return {
        "access_token": create_admin_token(admin.id),
        "token_type": "bearer",
        "username": admin.username,
    }


@router.get("/auth/me")
def admin_me(admin: Admin = Depends(get_current_admin)):
    return {"id": admin.id, "username": admin.username, "role": "admin"}


@router.get("/dashboard")
def dashboard(
    db: Session = Depends(get_db),
    admin: Admin = Depends(get_current_admin),
):
    from main import Farmer, MarketplaceProduct, MarketplaceOrder
    return {
        "farmers": db.query(Farmer).count(),
        "products": db.query(MarketplaceProduct).count(),
        "active_products": db.query(MarketplaceProduct).filter(
            MarketplaceProduct.is_active == True
        ).count(),
        "orders": db.query(MarketplaceOrder).count(),
        "revenue": round(
            sum(
                order.total_price
                for order in db.query(MarketplaceOrder).all()
            ),
            2,
        ),
        "content_records": db.query(AdminContent).count(),
    }


@router.get("/farmers")
def list_farmers(
    db: Session = Depends(get_db),
    admin: Admin = Depends(get_current_admin),
):
    from main import Farmer
    farmers = db.query(Farmer).order_by(Farmer.id.desc()).all()

    return [
        {
            "id": f.id,
            "full_name": f.full_name,
            "mobile": f.mobile,
            "email": f.email,
            "village": f.village,
            "district": f.district,
        }
        for f in farmers
    ]


@router.get("/products")
def list_products(
    db: Session = Depends(get_db),
    admin: Admin = Depends(get_current_admin),
):
    from main import MarketplaceProduct
    products = db.query(MarketplaceProduct).order_by(
        MarketplaceProduct.id.desc()
    ).all()

    return [
        {
            "id": p.id,
            "seller_id": p.seller_id,
            "title": p.title,
            "category": p.category,
            "price": p.price,
            "unit": p.unit,
            "quantity": p.quantity,
            "location": p.location,
            "is_active": p.is_active,
        }
        for p in products
    ]


@router.get("/orders")
def list_orders(
    db: Session = Depends(get_db),
    admin: Admin = Depends(get_current_admin),
):
    from main import MarketplaceOrder
    orders = db.query(MarketplaceOrder).order_by(
        MarketplaceOrder.id.desc()
    ).all()

    return [
        {
            "id": o.id,
            "product_title": o.product_title,
            "buyer_id": o.buyer_id,
            "seller_id": o.seller_id,
            "quantity": o.quantity,
            "total_price": o.total_price,
            "status": o.status,
            "created_at": o.created_at,
        }
        for o in orders
    ]


@router.get("/content/{category}")
def get_content(
    category: str,
    db: Session = Depends(get_db),
    admin: Admin = Depends(get_current_admin),
):
    allowed = {"crops", "diseases", "fertilizers", "pesticides", "vendors", "prices"}

    if category not in allowed:
        raise HTTPException(status_code=400, detail="Invalid content category.")

    records = db.query(AdminContent).filter(
        AdminContent.category == category
    ).order_by(AdminContent.id.desc()).all()

    return [
        {
            "id": r.id,
            "name": r.name,
            "description": r.description,
            "details": r.details,
            "price": r.price,
            "location": r.location,
            "is_active": r.is_active,
        }
        for r in records
    ]


@router.post("/content/{category}", status_code=201)
def create_content(
    category: str,
    data: ContentCreate,
    db: Session = Depends(get_db),
    admin: Admin = Depends(get_current_admin),
):
    allowed = {"crops", "diseases", "fertilizers", "pesticides", "vendors", "prices"}

    if category not in allowed:
        raise HTTPException(status_code=400, detail="Invalid content category.")

    record = AdminContent(
        category=category,
        name=data.name.strip(),
        description=data.description.strip(),
        details=data.details.strip(),
        price=data.price,
        location=data.location.strip(),
        is_active=data.is_active,
        created_at=datetime.now(timezone.utc).isoformat(),
    )

    db.add(record)
    db.commit()
    db.refresh(record)

    return {"message": "Record created.", "id": record.id}


@router.put("/content/{category}/{record_id}")
def update_content(
    category: str,
    record_id: int,
    data: ContentCreate,
    db: Session = Depends(get_db),
    admin: Admin = Depends(get_current_admin),
):
    record = db.query(AdminContent).filter(
        AdminContent.id == record_id,
        AdminContent.category == category,
    ).first()

    if not record:
        raise HTTPException(status_code=404, detail="Record not found.")

    record.name = data.name.strip()
    record.description = data.description.strip()
    record.details = data.details.strip()
    record.price = data.price
    record.location = data.location.strip()
    record.is_active = data.is_active

    db.commit()

    return {"message": "Record updated."}


@router.delete("/content/{category}/{record_id}")
def delete_content(
    category: str,
    record_id: int,
    db: Session = Depends(get_db),
    admin: Admin = Depends(get_current_admin),
):
    record = db.query(AdminContent).filter(
        AdminContent.id == record_id,
        AdminContent.category == category,
    ).first()

    if not record:
        raise HTTPException(status_code=404, detail="Record not found.")

    db.delete(record)
    db.commit()

    return {"message": "Record deleted."}


@router.get("/ai-analytics")
def ai_analytics(admin: Admin = Depends(get_current_admin)):
    return {
        "model_status": "Model configured",
        "model_metrics": {
            "accuracy": None,
            "precision": None,
            "recall": None,
            "f1_score": None,
        },
        "notice": (
            "Evaluation metrics are not yet available. "
            "They must be calculated using a labelled test dataset; "
            "no performance values are being fabricated."
        ),
    }
