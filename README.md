# FitSole

A shoe store app in Flutter with its own Node.js and MySQL backend, eSewa payment, and an admin side for managing products.

<p>
  <img src="docs/screenshots/home.png" alt="Home" width="230">
  <img src="docs/screenshots/product.png" alt="Product page" width="230">
  <img src="docs/screenshots/cart.png" alt="Cart" width="230">
  <img src="docs/screenshots/wishlist.png" alt="Wishlist" width="230">
  <img src="docs/screenshots/profile.png" alt="Profile" width="230">
  <img src="docs/screenshots/login.png" alt="Login" width="230">
</p>

Screenshots come from the app running locally with made-up demo data.

## Features

**Shopping**
- Flash sale banners, brands, categories and search
- Product page with colours, sizes, ratings and reviews. The page colour is taken from the product photo.
- Cart, wishlist and saved delivery addresses by province, district and city
- Pay with eSewa or cash on delivery, then follow your orders
- Email sign-up with a one-time code, and a login that is remembered

**Admin**
- Separate admin login (tap three times on the login page)
- Add, edit and delete products with colours, sizes, stock and discounts
- See users

## Built with

| Part | Tools |
|---|---|
| App | Flutter, BLoC, Dio and http, fl_chart, secure storage |
| Backend | Node.js, Express, MySQL, JWT, bcrypt, Nodemailer |
| Payment | eSewa Flutter SDK (included in `esewa_flutter_sdk/`) |

## Run it

You need Flutter 3.22 or newer (tested with 3.24), Node.js and MySQL.

**1. Database.** Create it with the SQL below, then add products from the admin side.

<details>
<summary>Database tables</summary>

```sql
CREATE DATABASE fitsole;
USE fitsole;
CREATE TABLE users (id INT AUTO_INCREMENT PRIMARY KEY, fullName VARCHAR(100) NOT NULL, email VARCHAR(150) NOT NULL UNIQUE, password VARCHAR(255) NOT NULL, otp INT, is_verified TINYINT(1) DEFAULT 0, verification_token VARCHAR(255), created_at DATETIME DEFAULT CURRENT_TIMESTAMP);
CREATE TABLE admin_users (id INT AUTO_INCREMENT PRIMARY KEY, username VARCHAR(100) UNIQUE, password VARCHAR(255));
CREATE TABLE products (id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(150), description TEXT, price DOUBLE, discount_percentage DOUBLE DEFAULT 0, image_url TEXT, category VARCHAR(80), brand VARCHAR(80), createdAt DATETIME DEFAULT CURRENT_TIMESTAMP, quantity INT DEFAULT 0, quantity_sold INT DEFAULT 0);
CREATE TABLE Colors (id INT AUTO_INCREMENT PRIMARY KEY, color_hex VARCHAR(9) UNIQUE);
CREATE TABLE Sizes (id INT AUTO_INCREMENT PRIMARY KEY, size_name VARCHAR(10) UNIQUE);
CREATE TABLE ProductColors (product_id INT, color_id INT, PRIMARY KEY (product_id, color_id));
CREATE TABLE ProductSizes (product_id INT, size_id INT, PRIMARY KEY (product_id, size_id));
CREATE TABLE ProductRatings (id INT AUTO_INCREMENT PRIMARY KEY, product_id INT, user_id INT, rating INT, review TEXT, created_at DATETIME);
CREATE TABLE cart_items (id INT AUTO_INCREMENT PRIMARY KEY, user_id INT, product_id INT, quantity INT, color_name VARCHAR(20), size_name VARCHAR(10));
CREATE TABLE wishlist_items (user_id INT, product_id INT, PRIMARY KEY (user_id, product_id));
CREATE TABLE provinces (province_id INT PRIMARY KEY, province_name VARCHAR(80));
CREATE TABLE districts (district_id INT PRIMARY KEY, province_id INT, district_name VARCHAR(80));
CREATE TABLE cities (city_id INT PRIMARY KEY, district_id INT, city_name VARCHAR(80));
CREATE TABLE shipping_information (id INT AUTO_INCREMENT PRIMARY KEY, user_id INT, full_name VARCHAR(100), address VARCHAR(150), postal_code VARCHAR(10), phone_number VARCHAR(20), province_id INT, district_id INT, city_id INT);
CREATE TABLE orders (order_id INT AUTO_INCREMENT PRIMARY KEY, user_id INT, address_id INT, total_amount DOUBLE, payment_method VARCHAR(40), order_status VARCHAR(40) DEFAULT 'Pending', order_date DATETIME DEFAULT CURRENT_TIMESTAMP);
CREATE TABLE orderitems (id INT AUTO_INCREMENT PRIMARY KEY, order_id INT, product_id INT, product_name VARCHAR(150), quantity INT, price DOUBLE, selected_size VARCHAR(10), selected_color VARCHAR(20));
```

On Linux, set `lower_case_table_names=1`, because the code mixes `Users` and `users`.
</details>

**2. Backend.** Set your MySQL login at the top of `backend/index.js`. The mail account that sends the codes comes from two environment variables:

```bat
cd backend
npm install
set MAIL_USER=you@gmail.com
set MAIL_PASS=your-app-password
npm start
```

The API runs at `http://localhost:3000`. On macOS or Linux, use `export` in place of `set`.

To create an admin:

```bash
curl -X POST http://localhost:3000/admin/signup -H "Content-Type: application/json" -d "{\"userName\":\"admin\",\"password\":\"choose-a-password\"}"
```

**3. App.** Put your computer's address in `lib/data/env/env.dart`, then:

```bash
flutter pub get
flutter run
```

eSewa payment works on Android and iOS only.

## Where things are

| Path | What it holds |
|---|---|
| `lib/domain/` | BLoCs, models, services and repositories |
| `lib/presentation/` | Customer screens and widgets |
| `lib/adminAccess/` | Admin screens |
| `backend/index.js` | The whole API |

## Status

A student project. The admin API does not check who is calling yet, so run it locally only.
