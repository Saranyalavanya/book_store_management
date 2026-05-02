"""
BOOKSTORE MANAGEMENT SYSTEM v3 - Flask Backend
Run: python app.py
Install: pip install flask flask-cors mysql-connector-python
"""

from flask import Flask, request, jsonify
from flask_cors import CORS
import mysql.connector

app = Flask(__name__)
CORS(app)

DB_CONFIG = {
    "host": "localhost", "user": "root",
    "password": "", "database": "bookstore_db", "port": 3306
}

def get_conn():
    return mysql.connector.connect(**DB_CONFIG)

def query(sql, params=None, fetch=True):
    conn = get_conn()
    cur = conn.cursor(dictionary=True)
    cur.execute(sql, params or ())
    if fetch:
        result = cur.fetchall()
        cur.close(); conn.close()
        return result
    conn.commit()
    lid = cur.lastrowid
    cur.close(); conn.close()
    return lid

# AUTH
@app.route("/api/login", methods=["POST"])
def login():
    d = request.json
    rows = query("SELECT * FROM users WHERE username=%s AND password=%s",
                 (d.get("username"), d.get("password")))
    if not rows:
        return jsonify({"error": "Invalid credentials"}), 401
    u = rows[0]
    return jsonify({"id": u["id"], "username": u["username"], "role": u["role"],
                    "name": u["name"], "email": u["email"]})

@app.route("/api/register", methods=["POST"])
def register():
    d = request.json
    try:
        uid = query("INSERT INTO users (username,password,role,name,email,phone) VALUES (%s,%s,'user',%s,%s,%s)",
                    (d["username"], d["password"], d.get("name"), d.get("email"), d.get("phone")), fetch=False)
        query("INSERT INTO notifications (user_id,title,message) VALUES (%s,%s,%s)",
              (uid, "Welcome to BookShelf!", f"Hello {d.get('name','there')}! Start exploring our collection."), fetch=False)
        return jsonify({"id": uid, "message": "Registered successfully"}), 201
    except Exception as e:
        return jsonify({"error": str(e)}), 400

# BOOKS
@app.route("/api/books", methods=["GET"])
def get_books():
    search   = request.args.get("search", "")
    category = request.args.get("category", "")
    sql = """SELECT b.id,b.title,b.isbn,b.price,b.stock,b.publisher,b.published_year,b.description,b.cover_color,b.cover_image,
                    a.name AS author, a.id AS author_id,
                    c.name AS category, c.id AS category_id
             FROM books b
             LEFT JOIN authors a ON b.author_id=a.id
             LEFT JOIN categories c ON b.category_id=c.id
             WHERE (b.title LIKE %s OR a.name LIKE %s OR b.isbn LIKE %s OR b.description LIKE %s)"""
    params = [f"%{search}%"]*4
    if category:
        sql += " AND c.name=%s"; params.append(category)
    sql += " ORDER BY b.title"
    return jsonify(query(sql, params))

@app.route("/api/books/<int:bid>", methods=["GET"])
def get_book(bid):
    rows = query("""SELECT b.*,a.name AS author,c.name AS category FROM books b
                    LEFT JOIN authors a ON b.author_id=a.id
                    LEFT JOIN categories c ON b.category_id=c.id WHERE b.id=%s""", (bid,))
    return jsonify(rows[0] if rows else {}), (200 if rows else 404)

@app.route("/api/books", methods=["POST"])
def add_book():
    d = request.json
    lid = query("""INSERT INTO books (title,isbn,author_id,category_id,price,stock,publisher,published_year,description,cover_color,cover_image)
                   VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)""",
                (d["title"],d.get("isbn"),d.get("author_id"),d.get("category_id"),
                 d["price"],d["stock"],d.get("publisher"),d.get("published_year") or None,
                 d.get("description"),d.get("cover_color","#c8822a"),d.get("cover_image")), fetch=False)
    return jsonify({"id": lid, "message": "Book added"}), 201

@app.route("/api/books/<int:bid>", methods=["PUT"])
def update_book(bid):
    d = request.json
    query("""UPDATE books SET title=%s,isbn=%s,author_id=%s,category_id=%s,price=%s,
             stock=%s,publisher=%s,published_year=%s,description=%s,cover_color=%s,cover_image=%s WHERE id=%s""",
          (d["title"],d.get("isbn"),d.get("author_id"),d.get("category_id"),d["price"],
           d["stock"],d.get("publisher"),d.get("published_year") or None,
           d.get("description"),d.get("cover_color","#c8822a"),d.get("cover_image"),bid), fetch=False)
    return jsonify({"message": "Book updated"})

@app.route("/api/books/<int:bid>", methods=["DELETE"])
def delete_book(bid):
    query("DELETE FROM books WHERE id=%s", (bid,), fetch=False)
    return jsonify({"message": "Book deleted"})

# AUTHORS & CATEGORIES
@app.route("/api/authors", methods=["GET"])
def get_authors():
    return jsonify(query("SELECT * FROM authors ORDER BY name"))

@app.route("/api/authors", methods=["POST"])
def add_author():
    d = request.json
    lid = query("INSERT INTO authors (name,bio,email) VALUES (%s,%s,%s)",
                (d["name"],d.get("bio"),d.get("email")), fetch=False)
    return jsonify({"id": lid}), 201

@app.route("/api/authors/<int:aid>", methods=["DELETE"])
def del_author(aid):
    query("DELETE FROM authors WHERE id=%s",(aid,),fetch=False)
    return jsonify({"message":"deleted"})

@app.route("/api/categories", methods=["GET"])
def get_categories():
    return jsonify(query("SELECT * FROM categories ORDER BY name"))

@app.route("/api/categories", methods=["POST"])
def add_category():
    d = request.json
    lid = query("INSERT INTO categories (name,description) VALUES (%s,%s)",
                (d["name"],d.get("description")), fetch=False)
    return jsonify({"id": lid}), 201

# USERS
@app.route("/api/users", methods=["GET"])
def get_users():
    return jsonify(query("SELECT id,username,name,email,phone,address,role,created_at FROM users WHERE role='user' ORDER BY name"))

@app.route("/api/users/<int:uid>", methods=["GET"])
def get_user(uid):
    rows = query("SELECT id,username,name,email,phone,address,role,created_at FROM users WHERE id=%s",(uid,))
    return jsonify(rows[0] if rows else {}), (200 if rows else 404)

@app.route("/api/users/<int:uid>", methods=["DELETE"])
def delete_user(uid):
    query("DELETE FROM users WHERE id=%s",(uid,),fetch=False)
    return jsonify({"message":"User deleted"})

# CART
@app.route("/api/cart/<int:uid>", methods=["GET"])
def get_cart(uid):
    return jsonify(query("""SELECT c.id,c.quantity,b.id AS book_id,b.title,b.price,b.cover_color,b.cover_image,a.name AS author
                            FROM cart c JOIN books b ON c.book_id=b.id LEFT JOIN authors a ON b.author_id=a.id
                            WHERE c.user_id=%s ORDER BY c.added_at DESC""", (uid,)))

@app.route("/api/cart", methods=["POST"])
def add_cart():
    d = request.json
    try:
        query("INSERT INTO cart (user_id,book_id,quantity) VALUES (%s,%s,%s) ON DUPLICATE KEY UPDATE quantity=quantity+%s",
              (d["user_id"],d["book_id"],d.get("quantity",1),d.get("quantity",1)), fetch=False)
        return jsonify({"message": "Added to cart"}), 201
    except Exception as e:
        return jsonify({"error": str(e)}), 400

@app.route("/api/cart/<int:uid>/<int:book_id>", methods=["PUT"])
def update_cart(uid, book_id):
    d = request.json
    query("UPDATE cart SET quantity=%s WHERE user_id=%s AND book_id=%s",
          (d["quantity"],uid,book_id), fetch=False)
    return jsonify({"message": "Cart updated"})

@app.route("/api/cart/<int:uid>/<int:book_id>", methods=["DELETE"])
def remove_cart(uid, book_id):
    query("DELETE FROM cart WHERE user_id=%s AND book_id=%s",(uid,book_id),fetch=False)
    return jsonify({"message": "Removed from cart"})

@app.route("/api/cart/<int:uid>/clear", methods=["DELETE"])
def clear_cart(uid):
    query("DELETE FROM cart WHERE user_id=%s",(uid,),fetch=False)
    return jsonify({"message": "Cart cleared"})

# WISHLIST
@app.route("/api/wishlist/<int:uid>", methods=["GET"])
def get_wishlist(uid):
    return jsonify(query("""SELECT w.id,b.id AS book_id,b.title,b.price,b.cover_color,b.cover_image,b.stock,a.name AS author
                            FROM wishlist w JOIN books b ON w.book_id=b.id LEFT JOIN authors a ON b.author_id=a.id
                            WHERE w.user_id=%s ORDER BY w.added_at DESC""", (uid,)))

@app.route("/api/wishlist", methods=["POST"])
def add_wishlist():
    d = request.json
    try:
        query("INSERT IGNORE INTO wishlist (user_id,book_id) VALUES (%s,%s)",
              (d["user_id"],d["book_id"]), fetch=False)
        return jsonify({"message": "Added to wishlist"}), 201
    except Exception as e:
        return jsonify({"error": str(e)}), 400

@app.route("/api/wishlist/<int:uid>/<int:book_id>", methods=["DELETE"])
def remove_wishlist(uid, book_id):
    query("DELETE FROM wishlist WHERE user_id=%s AND book_id=%s",(uid,book_id),fetch=False)
    return jsonify({"message": "Removed"})

# ORDERS
@app.route("/api/orders/user/<int:uid>", methods=["GET"])
def get_user_orders(uid):
    return jsonify(query("""SELECT o.*,COUNT(oi.id) AS item_count FROM orders o
                            LEFT JOIN order_items oi ON o.id=oi.order_id
                            WHERE o.user_id=%s GROUP BY o.id ORDER BY o.order_date DESC""", (uid,)))

@app.route("/api/orders/<int:oid>", methods=["GET"])
def get_order(oid):
    order = query("""SELECT o.*,u.name AS customer_name,u.email,u.phone FROM orders o
                     LEFT JOIN users u ON o.user_id=u.id WHERE o.id=%s""", (oid,))
    if not order: return jsonify({}), 404
    items = query("""SELECT oi.*,b.title,b.cover_color,b.cover_image FROM order_items oi
                     JOIN books b ON oi.book_id=b.id WHERE oi.order_id=%s""", (oid,))
    r = order[0]; r["items"] = items
    return jsonify(r)

@app.route("/api/orders", methods=["POST"])
def create_order():
    d = request.json
    total = sum(i["quantity"]*i["unit_price"] for i in d["items"])
    oid = query("INSERT INTO orders (user_id,total_amount,status,payment_method,payment_status,address) VALUES (%s,%s,'confirmed',%s,'paid',%s)",
                (d["user_id"],total,d.get("payment_method","cod"),d.get("address","")), fetch=False)
    for item in d["items"]:
        query("INSERT INTO order_items (order_id,book_id,quantity,unit_price) VALUES (%s,%s,%s,%s)",
              (oid,item["book_id"],item["quantity"],item["unit_price"]), fetch=False)
        query("UPDATE books SET stock=GREATEST(stock-%s,0) WHERE id=%s",
              (item["quantity"],item["book_id"]), fetch=False)
    query("INSERT INTO notifications (user_id,title,message) VALUES (%s,%s,%s)",
          (d["user_id"], f"Order #{oid} Confirmed! 🎉",
           f"Your order of {len(d['items'])} book(s) worth ₹{total:.2f} has been confirmed. Thank you for shopping!"), fetch=False)
    return jsonify({"id": oid, "message": "Order placed"}), 201

@app.route("/api/orders/all", methods=["GET"])
def get_all_orders():
    return jsonify(query("""SELECT o.*,u.name AS customer,COUNT(oi.id) AS item_count
                            FROM orders o LEFT JOIN users u ON o.user_id=u.id
                            LEFT JOIN order_items oi ON o.id=oi.order_id
                            GROUP BY o.id ORDER BY o.order_date DESC"""))

@app.route("/api/orders/<int:oid>/status", methods=["PUT"])
def update_status(oid):
    d = request.json
    query("UPDATE orders SET status=%s WHERE id=%s",(d["status"],oid),fetch=False)
    return jsonify({"message":"Updated"})

# NOTIFICATIONS
@app.route("/api/notifications/<int:uid>", methods=["GET"])
def get_notifs(uid):
    return jsonify(query("SELECT * FROM notifications WHERE user_id=%s ORDER BY created_at DESC",(uid,)))

@app.route("/api/notifications/<int:nid>/read", methods=["PUT"])
def mark_read(nid):
    query("UPDATE notifications SET is_read=1 WHERE id=%s",(nid,),fetch=False)
    return jsonify({"message":"marked"})

@app.route("/api/notifications/user/<int:uid>/readall", methods=["PUT"])
def mark_all_read(uid):
    query("UPDATE notifications SET is_read=1 WHERE user_id=%s",(uid,),fetch=False)
    return jsonify({"message":"all read"})

# DASHBOARD
@app.route("/api/dashboard")
def dashboard():
    return jsonify({
        "total_books":   query("SELECT COUNT(*) AS c FROM books")[0]["c"],
        "total_users":   query("SELECT COUNT(*) AS c FROM users WHERE role='user'")[0]["c"],
        "total_orders":  query("SELECT COUNT(*) AS c FROM orders")[0]["c"],
        "revenue":       float(query("SELECT COALESCE(SUM(total_amount),0) AS r FROM orders WHERE payment_status='paid'")[0]["r"]),
        "low_stock":     query("SELECT title,stock FROM books WHERE stock<10 ORDER BY stock LIMIT 5"),
        "recent_orders": query("""SELECT o.id,u.name AS customer,o.total_amount,o.status,o.order_date
                                  FROM orders o LEFT JOIN users u ON o.user_id=u.id
                                  ORDER BY o.order_date DESC LIMIT 5"""),
    })

if __name__ == "__main__":
    app.run(debug=True, port=5000)
