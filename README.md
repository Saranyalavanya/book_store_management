# 📚 BookShelf v2 — Full Role-Based Bookstore System
**DBMS Project | HTML/CSS/JS + Python Flask + MySQL (XAMPP)**

---

## 📁 Project Structure
```
bookstore2/
├── index.html     ← Login Page (Admin / User role selection)
├── admin.html     ← Admin Dashboard
├── user.html      ← User Dashboard
├── app.py         ← Flask Backend (Python)
├── database.sql   ← MySQL Schema + Sample Data
└── README.md
```

---

## 🚀 Setup (3 Steps)

### Step 1 — Database
1. Start XAMPP → Start Apache & MySQL
2. Open http://localhost/phpmyadmin
3. Click Import → select `database.sql` → Go ✅

### Step 2 — Backend
```bash
pip install flask flask-cors mysql-connector-python
python app.py
# Runs on http://localhost:5000
```

### Step 3 — Frontend
Open `index.html` in your browser. Done!

---

## 🔐 Login Credentials

| Role  | Username | Password |
|-------|----------|----------|
| Admin | admin    | admin123 |
| User  | arjun    | user123  |
| User  | priya    | user123  |
| User  | rahul    | user123  |

---

## 🛡️ Admin Features
- **Dashboard** — stats, recent orders, low stock alerts
- **Books** — Add / Edit / Delete books (with cover color picker)
- **Authors** — Add / Delete authors
- **Categories** — Add categories
- **User Details** — View all registered users, view full profile, delete
- **Orders** — View all orders, update order status
- **Logout**

## 👤 User Features
- **Shop / Search** — Browse all books, filter by category, search
- **Book Detail** — Full book info popup
- **Cart** — Add/remove/update quantity, see total
- **Wishlist** — Save books for later, move to cart
- **Orders** — View personal order history
- **Checkout** — Delivery address + payment method (COD/UPI/Card/NetBanking)
- **Bill Download** — Download formatted .txt bill for any order
- **Notifications** — Real-time notifications, mark read/unread
- **Logout**

---

## 🗄️ Database Tables

| Table           | Purpose                          |
|-----------------|----------------------------------|
| `users`         | Admin + customer accounts        |
| `categories`    | Book genres                      |
| `authors`       | Author details                   |
| `books`         | Inventory, pricing, stock        |
| `cart`          | User shopping carts              |
| `wishlist`      | User wishlists                   |
| `orders`        | Order headers                    |
| `order_items`   | Items per order                  |
| `notifications` | User notification messages       |

---

## ⚙️ Config
Edit `app.py` if your MySQL password is not empty:
```python
DB_CONFIG = { ..., "password": "your_password", ... }
```
