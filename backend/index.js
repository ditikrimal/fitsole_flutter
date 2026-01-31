const express = require("express");
const bodyParser = require("body-parser");
const cors = require("cors");
const mysql = require("mysql2/promise"); // Use promise-based API
const bcrypt = require("bcryptjs"); // Use bcryptjs
const saltRounds = 10;
const nodemailer = require("nodemailer");
const crypto = require("crypto");
const jwt = require("jsonwebtoken");
const { connect } = require("http2");

const app = express();
const port = process.env.PORT || 3000;

app.use(cors());
app.use(bodyParser.json());

// MySQL connection
const dbConfig = {
  host: "localhost",
  user: "root",
  password: "",
  database: "fitsole",
};

const transporter = nodemailer.createTransport({
  service: "Gmail",
  auth: {
    user: "fitsoleflutter@gmail.com",
    pass: "ttbq wsrp egch mkna",
  },
});

// Middleware to verify token
const authenticateToken = (req, res, next) => {
  const token = req.headers["authorization"]?.split(" ")[1]; // Assumes Bearer token format
  if (token == null) return res.sendStatus(401);

  jwt.verify(token, "passwordKey", (err, user) => {
    if (err) return res.sendStatus(403);
    req.user = user;
    next();
  });
};

// Helper function to check if email exists
const emailExists = async (email) => {
  const connection = await mysql.createConnection(dbConfig);
  try {
    const [results] = await connection.execute(
      "SELECT COUNT(*) AS count FROM users WHERE email = ?",
      [email]
    );
    return results[0].count > 0;
  } finally {
    await connection.end();
  }
};

// Routes
app.post("/user/signup", async (req, res) => {
  const { fullName, email, password } = req.body;

  try {
    const exists = await emailExists(email);
    if (exists) {
      return res
        .status(400)
        .json({ resp: false, message: "Email already exists" });
    }

    const hash = await bcrypt.hash(password, saltRounds);
    const otp = crypto.randomInt(100000, 999999);

    const connection = await mysql.createConnection(dbConfig);
    try {
      await transporter.sendMail({
        from: "your_email@gmail.com",
        to: email,
        subject: "Your OTP Code",
        text: `Your OTP code is ${otp}. It will expire in 10 minutes.`,
      });

      await connection.execute(
        "INSERT INTO users (fullName, email, password, otp, is_verified, created_at) VALUES (?, ?, ?, ?, 0, NOW())",
        [fullName, email, hash, otp]
      );

      res.status(200).json({
        resp: true,
        message: "User signed up successfully. OTP sent to email.",
      });
    } finally {
      await connection.end();
    }
  } catch (err) {
    console.error("Error:", err);
    res.status(500).json({ resp: false, message: "Internal server error" });
  }
});

app.post("/user/verify-otp", async (req, res) => {
  const { email, otp } = req.body;

  const connection = await mysql.createConnection(dbConfig);
  try {
    const [results] = await connection.execute(
      "SELECT otp FROM users WHERE email = ? AND is_verified = 0",
      [email]
    );

    if (results.length === 0) {
      return res.status(400).json({
        resp: false,
        message: "Invalid email or user already verified",
      });
    }

    const storedOtp = results[0].otp;

    if (parseInt(storedOtp, 10) === parseInt(otp, 10)) {
      await connection.execute(
        "UPDATE users SET is_verified = 1 WHERE email = ?",
        [email]
      );
      res
        .status(200)
        .json({ resp: true, message: "OTP verified successfully" });
    } else {
      res.status(400).json({ resp: false, message: "Invalid OTP" });
    }
  } catch (err) {
    console.error("Error:", err);
    res.status(500).json({ resp: false, message: "Internal server error" });
  } finally {
    await connection.end();
  }
});

app.post("/user/login", async (req, res) => {
  const { email, password } = req.body;

  const connection = await mysql.createConnection(dbConfig);
  try {
    const [results] = await connection.execute(
      "SELECT * FROM users WHERE email = ?",
      [email]
    );

    if (results.length === 0) {
      return res.status(400).json({ resp: false, message: "User not found" });
    }

    const user = results[0];
    const isMatch = await bcrypt.compare(password, user.password);

    if (isMatch) {
      if (user.is_verified === 0) {
        const verificationToken = crypto.randomBytes(20).toString("hex");
        const verificationLink = `http://192.168.1.88:3000/verify/${verificationToken}`;

        await connection.execute(
          "UPDATE users SET verification_token = ? WHERE email = ?",
          [verificationToken, email]
        );

        await transporter.sendMail({
          from: "your_email@gmail.com",
          to: email,
          subject: "Account Verification",
          html: `<p>Please verify your account by clicking the following link:</p><a href="${verificationLink}">Verify your account</a>`,
        });

        res.status(400).json({
          resp: false,
          message: "A verification link has been sent to your inbox.",
          messageStatus: "User not verified.",
        });
      } else {
        const token = jwt.sign({ id: user.id }, "passwordKey", {
          expiresIn: "24h",
        });
        res.status(200).json({
          resp: true,
          message: "Login successful",
          token: token,
          messageStatus: "User verified.",
        });
      }
    } else {
      res.status(400).json({
        resp: false,
        message: "Invalid Credentials.",
        messageStatus: "Error",
      });
    }
  } catch (err) {
    console.error("Error:", err);
    res.status(500).json({ resp: false, message: "Internal server error" });
  } finally {
    await connection.end();
  }
});

app.get("/verify/:token", async (req, res) => {
  const { token } = req.params;

  const connection = await mysql.createConnection(dbConfig);
  try {
    const [results] = await connection.execute(
      "SELECT email FROM users WHERE verification_token = ?",
      [token]
    );

    if (results.length === 0) {
      return res.status(400).json({
        resp: false,
        message: "Invalid or expired verification token",
      });
    }

    const email = results[0].email;

    await connection.execute(
      "UPDATE users SET is_verified = 1, verification_token = NULL WHERE email = ?",
      [email]
    );
    res
      .status(200)
      .json({ resp: true, message: "Account verified successfully" });
  } catch (err) {
    console.error("Error:", err);
    res.status(500).json({ resp: false, message: "Internal server error" });
  } finally {
    await connection.end();
  }
});

app.get("/user/get-user-by-id", authenticateToken, async (req, res) => {
  const userId = req.user.id; // Assuming `req.user` contains the user object after token authentication

  const connection = await mysql.createConnection(dbConfig);
  try {
    const [results] = await connection.execute(
      "SELECT id, fullName, email, is_verified, created_at FROM users WHERE id = ?",
      [userId]
    );

    if (results.length === 0) {
      return res.status(404).json({
        resp: false,
        message: "User not found",
      });
    }

    const user = results[0];

    res.status(200).json({
      resp: true,
      message: "User found",
      user: {
        id: user.id,
        fullName: user.fullName,
        email: user.email,
        is_verified: user.is_verified,
        created_at: user.created_at,
      },
    });
  } catch (error) {
    console.error("Error:", error);
    res.status(500).json({
      resp: false,
      message: "Internal server error",
    });
  } finally {
    await connection.end();
  }
});

app.post("/auth/renew-token", authenticateToken, async (req, res) => {
  const { id } = req.user;

  const connection = await mysql.createConnection(dbConfig);
  try {
    const [results] = await connection.execute(
      "SELECT * FROM users WHERE id = ?",
      [id]
    );

    if (results.length === 0) {
      return res.status(404).json({ resp: false, message: "User not found" });
    }

    const user = results[0];
    const newToken = jwt.sign({ id: user.id }, "passwordKey", {
      expiresIn: "10h",
    });

    res.status(200).json({
      resp: true,
      message: "Token renewed",
      token: newToken,
      messageStatus: "Success",
    });
  } catch (err) {
    console.error("Error:", err);
    res.status(500).json({ resp: false, message: "Internal server error" });
  } finally {
    await connection.end();
  }
});
app.get("/repositories/promo-banners", async (req, res) => {
  const connection = await mysql.createConnection(dbConfig);
  try {
    const [rows] = await connection.execute(`
      SELECT 
        p.*, 
        GROUP_CONCAT(DISTINCT c.color_hex) AS colors,
        GROUP_CONCAT(DISTINCT s.size_name) AS sizes,
        IFNULL(AVG(pr.rating), 0) AS average_rating,
        COUNT(DISTINCT pr.id) AS number_of_ratings  -- Use DISTINCT here to avoid counting duplicates
      FROM 
        products p
      LEFT JOIN 
        ProductColors pc ON p.id = pc.product_id
      LEFT JOIN 
        Colors c ON pc.color_id = c.id
      LEFT JOIN 
        ProductSizes ps ON p.id = ps.product_id
      LEFT JOIN 
        Sizes s ON ps.size_id = s.id
      LEFT JOIN 
        ProductRatings pr ON p.id = pr.product_id
      GROUP BY 
        p.id
      ORDER BY 
        p.discount_percentage DESC
      LIMIT 5;
    `);

    // Fetch reviews for each promo banner product
    const productIds = rows.map((row) => row.id);
    const [reviewRows] = await connection.execute(`
      SELECT 
        pr.product_id,
        pr.user_id,
        pr.rating,
        pr.review,
        pr.created_at,
        u.fullName AS user_name
      FROM 
        ProductRatings pr
      JOIN 
        Users u ON pr.user_id = u.id
      WHERE 
        pr.product_id IN (${productIds.join(",")})
    `);

    // Group reviews by product_id
    const reviewsByProduct = reviewRows.reduce((acc, review) => {
      if (!acc[review.product_id]) {
        acc[review.product_id] = [];
      }
      acc[review.product_id].push({
        userId: review.user_id,
        rating: review.rating,
        review: review.review,
        createdAt: review.created_at,
        userName: review.user_name,
      });
      return acc;
    }, {});

    // Format the results to match the expected JSON structure
    const banners = rows.map((row) => ({
      ...row,
      colors: row.colors ? row.colors.split(",") : [],
      sizes: row.sizes ? row.sizes.split(",") : [],
      average_rating: parseFloat(row.average_rating).toFixed(1), // Ensure it's a float with one decimal
      number_of_ratings: parseInt(row.number_of_ratings), // Ensure it's an integer
      reviews: reviewsByProduct[row.id] || [], // Attach the reviews for each product
    }));

    res.status(200).json({ resp: true, banners });
  } catch (error) {
    console.error("Error:", error);
    res.status(500).json({ resp: false, message: "Internal server error" });
  } finally {
    await connection.end();
  }
});

app.get("/products/brands", async (req, res) => {
  const connection = await mysql.createConnection(dbConfig);
  try {
    const [results] = await connection.execute(
      "SELECT DISTINCT brand FROM products"
    );
    res.status(200).json({ resp: true, brands: results });
  } catch (err) {
    console.error("Error:", err);
    res.status(500).json({ resp: false, message: "Internal server error" });
  } finally {
    await connection.end();
  }
});

app.get("/products/categories", async (req, res) => {
  const connection = await mysql.createConnection(dbConfig);
  try {
    const [results] = await connection.execute(
      `SELECT category, MIN(image_url) as image_url
       FROM products
       GROUP BY category`
    );

    // Transform the results to match your updated model
    const categories = results.map((row) => ({
      shoecategory: row.category,
      imageUrl: row.image_url,
    }));

    res.status(200).json({ resp: true, shoecategory: categories });
  } catch (err) {
    console.error("Error:", err);
    res.status(500).json({ resp: false, message: "Internal server error" });
  } finally {
    await connection.end();
  }
});
app.get("/api/products", async (req, res) => {
  const connection = await mysql.createConnection(dbConfig);
  try {
    const page = parseInt(req.query.page) || 1; // Default to page 1 if not provided
    const limit = parseInt(req.query.limit) || 10; // Default to 10 items per page if not provided
    const offset = (page - 1) * limit;

    const [rows] = await connection.execute(
      `
      SELECT 
        p.*, 
        GROUP_CONCAT(DISTINCT c.color_hex) AS colors,
        GROUP_CONCAT(DISTINCT s.size_name) AS sizes,
        IFNULL(AVG(pr.rating), 0) AS average_rating,
        COUNT(DISTINCT pr.id) AS number_of_ratings
      FROM 
        products p
      LEFT JOIN 
        ProductColors pc ON p.id = pc.product_id
      LEFT JOIN 
        Colors c ON pc.color_id = c.id
      LEFT JOIN 
        ProductSizes ps ON p.id = ps.product_id
      LEFT JOIN 
        Sizes s ON ps.size_id = s.id
      LEFT JOIN 
        ProductRatings pr ON p.id = pr.product_id
      GROUP BY 
        p.id
    ;
    `
    );

    // Fetch reviews for each product
    const productIds = rows.map((row) => row.id);
    const [reviewRows] = await connection.execute(`
      SELECT 
        pr.product_id,
        pr.user_id,
        pr.rating,
        pr.review,
        pr.created_at,
        u.fullName AS user_name
      FROM 
        ProductRatings pr
      JOIN 
        Users u ON pr.user_id = u.id
      WHERE 
        pr.product_id IN (${productIds.join(",")})
    `);

    // Group reviews by product_id
    const reviewsByProduct = reviewRows.reduce((acc, review) => {
      if (!acc[review.product_id]) {
        acc[review.product_id] = [];
      }
      acc[review.product_id].push({
        userId: review.user_id,
        rating: review.rating,
        review: review.review,
        createdAt: review.created_at,
        userName: review.user_name,
      });
      return acc;
    }, {});

    // Format the results to match the expected JSON structure
    const products = rows.map((row) => ({
      ...row,
      colors: row.colors ? row.colors.split(",") : [],
      sizes: row.sizes ? row.sizes.split(",") : [],
      average_rating: parseFloat(row.average_rating).toFixed(1), // Ensure it's a float with one decimal
      number_of_ratings: parseInt(row.number_of_ratings), // Ensure it's an integer
      reviews: reviewsByProduct[row.id] || [], // Attach the reviews for each product
    }));

    res.status(200).json({ resp: true, products });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Failed to load products" });
  } finally {
    await connection.end();
  }
});
app.post(
  "/api/products/:productId/reviews",
  authenticateToken, // Middleware that authenticates the token and sets req.user
  async (req, res) => {
    const { productId } = req.params;
    const { rating, review } = req.body;
    const userId = req.user.id; // Assuming authenticateToken middleware sets req.user

    if (!rating || !review) {
      return res
        .status(400)
        .json({ resp: false, message: "Rating and review are required" });
    }

    const connection = await mysql.createConnection(dbConfig);
    try {
      // Insert the review into the database
      await connection.execute(
        "INSERT INTO ProductRatings (product_id, user_id, rating, review, created_at) VALUES (?, ?, ?, ?, NOW())",
        [productId, userId, rating, review]
      );

      res.status(201).json({
        resp: true,
        message: "Review added successfully",
      });
    } catch (error) {
      console.error("Error:", error);
      res.status(500).json({ resp: false, message: "Internal server error" });
    } finally {
      await connection.end();
    }
  }
);

app.get("/api/products/search", async (req, res) => {
  const query = req.query.q; // Retrieve search query from query parameters

  if (!query) {
    return res
      .status(400)
      .json({ resp: false, message: "Search query is required" });
  }

  const connection = await mysql.createConnection(dbConfig);
  try {
    // Query to search products by name or description
    const [rows] = await connection.execute(
      "SELECT * FROM products WHERE name LIKE ? OR description LIKE ? OR category LIKE ?",
      [`%${query}%`, `%${query}%`, `%${query}%`]
    );

    if (rows.length === 0) {
      return res
        .status(404)
        .json({ resp: false, message: "No products found" });
    }

    res.status(200).json({ resp: true, products: rows });
  } catch (error) {
    console.error("Error:", error);
    res.status(500).json({ resp: false, message: "Internal server error" });
  } finally {
    await connection.end();
  }
});

app.get("/api/products/brand", async (req, res) => {
  const brand = req.query.b;
  if (!brand) {
    return res
      .status(400)
      .json({ resp: false, message: "Brand query is required" });
  }

  const connection = await mysql.createConnection(dbConfig);
  try {
    const [rows] = await connection.execute(
      "SELECT * FROM products WHERE brand = ?",
      [brand]
    );

    if (rows.length === 0) {
      return res
        .status(404)
        .json({ resp: false, message: "No products found" });
    }

    res.status(200).json({ resp: true, products: rows });
  } catch (error) {
    console.error("Error:", error);
    res.status(500).json({ resp: false, message: "Internal server error" });
  } finally {
    await connection.end();
  }
});

//Cart and Wishlist
app.post("/cart/add", authenticateToken, async (req, res) => {
  const user_id = req.user.id;
  const { product_id, quantity, color, size } = req.body;

  const connection = await mysql.createConnection(dbConfig);

  try {
    // Check if the product with the same color and size is already in the cart
    const [existingCartItems] = await connection.execute(
      "SELECT * FROM cart_items WHERE user_id = ? AND product_id = ? AND color_name = ? AND size_name = ?",
      [user_id, product_id, color, size]
    );

    if (existingCartItems.length > 0) {
      //Dont't update the quantity if the quantity in table is 1 and the value from the request is -1

      // If the item exists, update the quantity
      await connection.execute(
        "UPDATE cart_items SET quantity = quantity + ? WHERE user_id = ? AND product_id = ? AND color_name = ? AND size_name = ?",
        [quantity, user_id, product_id, color, size]
      );
      res.status(200).json({ message: "Cart updated successfully" });
    } else {
      // If the item doesn't exist, insert a new row
      await connection.execute(
        "INSERT INTO cart_items (user_id, product_id, quantity, color_name, size_name) VALUES (?, ?, ?, ?, ?)",
        [user_id, product_id, quantity, color, size]
      );
      res.status(200).json({ message: "Item added to cart successfully" });
    }
  } catch (error) {
    console.error("Error:", error);
    res.status(500).json({ error: "Failed to add item to cart" });
  } finally {
    await connection.end();
  }
});

app.post("/cart/remove", authenticateToken, async (req, res) => {
  const { product_id, size, color } = req.body; // Add size and color to the request body
  const user_id = req.user.id;

  const connection = await mysql.createConnection(dbConfig);

  try {
    // Remove the specific item with the matching product_id, size, and color
    await connection.execute(
      "DELETE FROM cart_items WHERE user_id = ? AND product_id = ? AND size_name = ? AND color_name = ?",
      [user_id, product_id, size, color]
    );

    res.status(200).json({ message: "Item removed from cart" });
  } catch (error) {
    res.status(500).json({ error: "Failed to remove item from cart" });
  } finally {
    await connection.end();
  }
});

app.get("/cart", authenticateToken, async (req, res) => {
  const user_id = req.user.id;

  const connection = await mysql.createConnection(dbConfig);

  try {
    const [cartItems] = await connection.execute(
      `SELECT 
         p.id, 
         p.name, 
         p.description, 
         p.price, 
         p.discount_percentage AS discountPercentage, 
         p.image_url AS imageUrl, 
         p.category, 
         p.brand, 
         p.createdAt AS createdAt, 
         p.quantity_sold AS quantitySold, 
         c.color_name, 
         c.size_name, 
         c.quantity 
       FROM products p 
       INNER JOIN cart_items c 
       ON p.id = c.product_id 
       WHERE c.user_id = ?`,
      [user_id]
    );

    // Map the results to match the CartItem model structure
    const formattedCartItems = cartItems.map((item) => ({
      product: {
        id: item.id,
        name: item.name,
        description: item.description,
        price: item.price,
        discountPercentage: item.discountPercentage,
        image_url: item.imageUrl,
        category: item.category,
        brand: item.brand,
        createdAt: item.createdAt,
        quantitySold: item.quantitySold,
        colors: [], // Assuming colors and sizes are handled separately
        sizes: [], // Assuming colors and sizes are handled separately
        numberOfRatings: 1,
        reviews: [], // Assuming reviews are handled separately
      },
      selectedColor: item.color_name,
      selectedSize: item.size_name,
      quantity: item.quantity,
    }));

    res.status(200).json(formattedCartItems);
  } catch (error) {
    console.error("Error:", error);
    res.status(500).json({ error: "Failed to retrieve cart items" });
  } finally {
    await connection.end();
  }
});

app.post("/wishlist/toggle", authenticateToken, async (req, res) => {
  const { product_id } = req.body;
  const user_id = req.user.id;

  const connection = await mysql.createConnection(dbConfig);

  try {
    const [existingItem] = await connection.execute(
      "SELECT * FROM wishlist_items WHERE user_id = ? AND product_id = ?",
      [user_id, product_id]
    );

    if (existingItem.length > 0) {
      await connection.execute(
        "DELETE FROM wishlist_items WHERE user_id = ? AND product_id = ?",
        [user_id, product_id]
      );
    } else {
      await connection.execute(
        "INSERT INTO wishlist_items (user_id, product_id) VALUES (?, ?)",
        [user_id, product_id]
      );
    }

    console.log("Item added to wishlist");

    res.status(200).json({ message: "Item added to wishlist" });
  } catch (error) {
    res.status(500).json({ error: "Failed to add item to wishlist" });
  }
});
app.get("/wishlist", authenticateToken, async (req, res) => {
  const user_id = req.user.id;
  const connection = await mysql.createConnection(dbConfig);

  try {
    const [wishlistItems] = await connection.execute(
      `
      SELECT 
        p.*, 
        GROUP_CONCAT(DISTINCT c.color_hex) AS colors,
        GROUP_CONCAT(DISTINCT s.size_name) AS sizes,
        IFNULL(AVG(pr.rating), 0) AS average_rating,
        COUNT(DISTINCT pr.id) AS number_of_ratings
      FROM 
        products p
      INNER JOIN 
        wishlist_items w ON p.id = w.product_id
      LEFT JOIN 
        ProductColors pc ON p.id = pc.product_id
      LEFT JOIN 
        Colors c ON pc.color_id = c.id
      LEFT JOIN 
        ProductSizes ps ON p.id = ps.product_id
      LEFT JOIN 
        Sizes s ON ps.size_id = s.id
      LEFT JOIN 
        ProductRatings pr ON p.id = pr.product_id
      WHERE 
        w.user_id = ?
      GROUP BY 
        p.id
      `,
      [user_id]
    );

    if (wishlistItems.length > 0) {
      const productIds = wishlistItems.map((row) => row.id);
      const [reviewRows] = await connection.execute(`
        SELECT 
          pr.product_id,
          pr.user_id,
          pr.rating,
          pr.review,
          pr.created_at,
          u.fullName AS user_name
        FROM 
          ProductRatings pr
        JOIN 
          Users u ON pr.user_id = u.id
        WHERE 
          pr.product_id IN (${productIds.join(",")})
      `);

      // Group reviews by product_id
      const reviewsByProduct = reviewRows.reduce((acc, review) => {
        if (!acc[review.product_id]) {
          acc[review.product_id] = [];
        }
        acc[review.product_id].push({
          userId: review.user_id,
          rating: review.rating,
          review: review.review,
          createdAt: review.created_at,
          userName: review.user_name,
        });
        return acc;
      }, {});

      // Format the results to match the expected JSON structure
      const products = wishlistItems.map((row) => ({
        ...row,
        colors: row.colors ? row.colors.split(",") : [],
        sizes: row.sizes ? row.sizes.split(",") : [],
        average_rating: parseFloat(row.average_rating).toFixed(1), // Ensure it's a float with one decimal
        number_of_ratings: parseInt(row.number_of_ratings), // Ensure it's an integer
        reviews: reviewsByProduct[row.id] || [], // Attach the reviews for each product
      }));

      res.status(200).json({ resp: true, products });
    } else {
      // If no products are in the wishlist, return an empty array
      res.status(200).json({ resp: true, products: [] });
    }
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Failed to retrieve wishlist items" });
  } finally {
    await connection.end();
  }
});
// Shipping Information
app.post("/shipping/add", authenticateToken, async (req, res) => {
  console.log("Request body:", req.body);
  const user_id = req.user.id;
  const {
    id,
    full_name,
    address,
    city_id,
    postal_code,
    phone_number,
    province_id,
    district_id,
  } = req.body;
  console.log("User ID:", user_id);

  const connection = await mysql.createConnection(dbConfig);

  try {
    // Check if the id provided is already in the database, if so, update the shipping information
    if (id) {
      await connection.execute(
        "UPDATE shipping_information SET full_name = ?, address = ?,  postal_code = ?, phone_number = ?, province_id = ?, district_id = ?, city_id= ? WHERE id = ?",
        [
          full_name || null, // Handle potential undefined values by providing a fallback
          address || null,
          postal_code || null,
          phone_number || null,
          province_id || null, // New field
          district_id || null, // New field
          city_id || null,
          id,
        ]
      );

      return res
        .status(200)
        .json({ message: "Shipping address updated successfully" });
    }
    await connection.execute(
      "INSERT INTO shipping_information (user_id, full_name, address, postal_code, phone_number, province_id, district_id, city_id) VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
      [
        user_id,
        full_name || null, // Handle potential undefined values by providing a fallback
        address || null,
        postal_code || null,
        phone_number || null,
        province_id || null, // New field
        district_id || null, // New field
        city_id || null,
      ]
    );

    res.status(200).json({ message: "Shipping address added successfully" });
  } catch (error) {
    console.error("Error adding shipping address:", error.message);
    res.status(500).json({ error: "Failed to add shipping address" });
  } finally {
    await connection.end();
  }
});
// GET /shipping-info/:userId - Get shipping information for a user
app.get("/shipping-info/:userId", async (req, res) => {
  const { userId } = req.params;

  // Ensure userId is provided
  if (!userId) {
    return res.status(400).json({ error: "User ID is required" });
  }

  const connection = await mysql.createConnection(dbConfig);

  try {
    // Updated query to include province, district, and city names
    const query = `
      SELECT 
        si.id,
        si.user_id,
        si.full_name,
        si.address,
        si.postal_code,
        si.phone_number,
        si.province_id,
        p.province_name,
        si.district_id,
        d.district_name,
        si.city_id,
        c.city_name
      FROM 
        shipping_information si
      LEFT JOIN 
        provinces p ON si.province_id = p.province_id
      LEFT JOIN 
        districts d ON si.district_id = d.district_id
      LEFT JOIN 
        cities c ON si.city_id = c.city_id
      WHERE 
        si.user_id = ?`;

    const [rows] = await connection.execute(query, [userId]);

    if (rows.length === 0) {
      return res
        .status(404)
        .json({ error: "No shipping information found for this user" });
    }

    res.status(200).json(rows);
  } catch (err) {
    console.error("Error fetching shipping information:", err.message);
    res.status(500).json({ error: "Failed to get shipping information" });
  } finally {
    await connection.end();
  }
});

// Remove shipping information
app.delete("/shipping/remove/:id", authenticateToken, async (req, res) => {
  const { id } = req.params;
  const user_id = req.user.id;

  const connection = await mysql.createConnection(dbConfig);

  try {
    await connection.execute(
      "DELETE FROM shipping_information WHERE id = ? AND user_id = ?",
      [id, user_id]
    );

    res.status(200).json({ message: "Shipping address removed successfully" });
  } catch (error) {
    console.error("Error:", error);
    res.status(500).json({ error: "Failed to remove shipping address" });
  } finally {
    await connection.end();
  }
});

// Get address like province, district, city
app.get("/provinces", async (req, res) => {
  const connection = await mysql.createConnection(dbConfig);

  try {
    const [rows] = await connection.execute("SELECT * FROM provinces");

    res.status(200).json(rows);
  } catch (error) {
    console.error("Error:", error);
    res.status(500).json({ error: "Failed to get provinces" });
  } finally {
    await connection.end();
  }
});

// Get districts by province ID
app.get("/districts", async (req, res) => {
  const { province_id } = req.query;
  const connection = await mysql.createConnection(dbConfig);

  try {
    const [rows] = await connection.execute(
      "SELECT * FROM Districts WHERE province_id = ?",
      [province_id]
    );
    res.status(200).json(rows);
  } catch (error) {
    console.error("Error fetching districts:", error);
    res.status(500).json({ error: "Failed to get districts" });
  } finally {
    await connection.end();
  }
});

// Get cities by district ID
app.get("/cities", async (req, res) => {
  const { district_id } = req.query;
  const connection = await mysql.createConnection(dbConfig);

  try {
    const [rows] = await connection.execute(
      "SELECT * FROM cities WHERE district_id = ?",
      [district_id]
    );
    res.status(200).json(rows);
  } catch (error) {
    console.error("Error fetching cities:", error);
    res.status(500).json({ error: "Failed to get cities" });
  } finally {
    await connection.end();
  }
});
// Place an order
app.post("/checkout/place-orders", authenticateToken, async (req, res) => {
  const { cart_items, total_amount, address_id, payment_method } = req.body;
  const user_id = req.user.id; // Extracted from the token by the authenticateToken middleware

  const connection = await mysql.createConnection(dbConfig);

  try {
    // Start a transaction
    await connection.beginTransaction();

    // Insert order details into the 'orders' table
    const [orderResult] = await connection.execute(
      "INSERT INTO orders (user_id, address_id, total_amount, payment_method) VALUES (?, ?, ?, ?)",
      [user_id, address_id, total_amount, payment_method]
    );

    const orderId = orderResult.insertId; // Get the ID of the newly created order

    // Insert each item from the cart into the 'order_items' table
    for (const item of cart_items) {
      const {
        product_id,
        product_name,
        quantity,
        price,
        selected_size,
        selected_color,
      } = item;

      await connection.execute(
        `INSERT INTO orderitems 
        (order_id, product_id, product_name, quantity, price, selected_size, selected_color) 
        VALUES (?, ?, ?, ?, ?, ?, ?)`,
        [
          orderId,
          product_id,
          product_name,
          quantity,
          price,
          selected_size,
          selected_color,
        ]
      );
    }

    // Clear the user's cart_items after the order is placed successfully
    await connection.execute("DELETE FROM cart_items WHERE user_id = ?", [
      user_id,
    ]);

    // Commit the transaction
    await connection.commit();

    // Send response on successful order placement and cart clearing
    res.status(200).json({
      resp: true,
      message: "Order placed successfully and cart cleared",
      order_id: orderId,
    });
  } catch (error) {
    // Rollback transaction in case of any failure
    await connection.rollback();

    console.error("Error placing order:", error);
    res.status(500).json({ resp: false, message: "Failed to place order" });
  } finally {
    await connection.end();
  }
});

// Get orders by user ID
app.get("/orders/:userId", authenticateToken, async (req, res) => {
  const { userId } = req.params;
  const connection = await mysql.createConnection(dbConfig);

  try {
    const [rows] = await connection.execute(
      `
    SELECT 
  orders.order_id, 
  orders.order_date, 
orders.total_amount , 
  orders.order_status,
  orderitems.product_id, 
  orderitems.product_name, 
  orderitems.price, 
  orderitems.quantity, 
  orderitems.selected_size, 
  orderitems.selected_color,
  products.image_url AS product_image_url
FROM orders
JOIN orderitems ON orders.order_id = orderitems.order_id
JOIN products ON orderitems.product_id = products.id
WHERE orders.user_id = ?
ORDER BY orders.order_date DESC;

      `,
      [userId]
    );

    // Transform the data to group items under the same order
    const ordersGrouped = rows.reduce((acc, currentOrder) => {
      const existingOrderIndex = acc.findIndex(
        (order) => order.order_id === currentOrder.order_id
      );

      const orderItem = {
        product_id: currentOrder.product_id,
        product_name: currentOrder.product_name,
        product_image_url: currentOrder.product_image_url,
        quantity: currentOrder.quantity,
        price: currentOrder.price,
        selected_size: currentOrder.selected_size,
        selected_color: currentOrder.selected_color,
      };

      if (existingOrderIndex !== -1) {
        // Add the item to the existing order
        acc[existingOrderIndex].order_items.push(orderItem);
      } else {
        // Create a new order entry
        acc.push({
          order_id: currentOrder.order_id,
          order_date: currentOrder.order_date,
          total_amount: currentOrder.total_amount,
          status: currentOrder.order_status, // Ensure this is the right column
          order_items: [orderItem],
        });
      }
      return acc;
    }, []);
    console.log("Orders grouped:", JSON.stringify(ordersGrouped, null, 2));
    res.status(200).json(ordersGrouped);
  } catch (error) {
    console.error("Error fetching orders:", error);
    res.status(500).json({ message: "Failed to fetch orders", error });
  } finally {
    await connection.end();
  }
});
// Admin Account Add
app.post("/admin/signup", async (req, res) => {
  const { userName, password } = req.body;

  const connection = await mysql.createConnection(dbConfig);

  try {
    // Check if the email is already in use
    const [existingAdmins] = await connection.execute(
      "SELECT * FROM admin_users WHERE username = ?",
      [userName]
    );

    if (existingAdmins.length > 0) {
      return res.status(400).json({ message: "Username already in use" });
    }

    // Hash the password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Insert the new admin into the database
    await connection.execute(
      "INSERT INTO admin_users (username, password) VALUES (?, ?)",
      [userName, hashedPassword]
    );

    res.status(200).json({ message: "Admin added successfully" });
  } catch (error) {
    console.error("Error adding admin:", error);
    res.status(500).json({ message: "Failed to add admin" });
  } finally {
    await connection.end();
  }
});
// Admin Account Login
app.post("/admin/login", async (req, res) => {
  const { userName, password } = req.body;

  const connection = await mysql.createConnection(dbConfig);

  try {
    // Check if the admin exists
    const [existingAdmins] = await connection.execute(
      "SELECT * FROM admin_users WHERE username = ?",
      [userName]
    );

    if (existingAdmins.length === 0) {
      return res.status(400).json({ message: "Invalid credentials" });
    }

    const admin = existingAdmins[0];
    const isMatch = await bcrypt.compare(password, admin.password);

    if (isMatch) {
      const token = jwt.sign({ id: admin.id }, "passwordKey", {
        expiresIn: "24h",
      });

      // Return necessary fields for the AdminUser model
      res.status(200).json({
        success: true,
        message: "Login successful",
        data: {
          id: admin.id,
          username: admin.username,
          name: admin.name, // Assuming there is a 'name' column in your DB
          role: admin.role, // Assuming there is a 'role' column in your DB
          token: token,
        },
      });
    } else {
      res.status(400).json({ message: "Invalid credentials" });
    }
  } catch (error) {
    console.error("Error:", error);
    res.status(500).json({ message: "Internal server error" });
  } finally {
    await connection.end();
  }
});

// Admin Get Users
app.get("/admin/users", async (req, res) => {
  const connection = await mysql.createConnection(dbConfig);

  try {
    const [rows] = await connection.execute("SELECT * FROM Users");

    res.status(200).json(rows);
  } catch (error) {
    console.error("Error:", error);
    res.status(500).json({ error: "Failed to get users" });
  } finally {
    await connection.end();
  }
});

// Admin Product Add
app.post("/api/admin/add/products", async (req, res) => {
  const {
    name,
    description,
    price,
    discount_percentage,
    image_url,
    category,
    brand,
    createdAt,
    quantity,
    colors, // Array of color hex codes (e.g., ['#A0522D'])
    sizes, // Array of size values (e.g., ['9'])
  } = req.body;

  const connection = await mysql.createConnection(dbConfig);

  try {
    // Start a transaction
    await connection.beginTransaction();

    // Step 1: Insert the product into the 'products' table
    const [productResult] = await connection.execute(
      `INSERT INTO products (name, description, price, discount_percentage, image_url, category, brand, createdAt, quantity) 
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        name,
        description,
        price,
        discount_percentage,
        image_url,
        category,
        brand,
        createdAt,
        quantity,
      ]
    );

    const productId = productResult.insertId; // Get the newly inserted product ID

    // Step 2: Insert colors into the 'ProductColors' table
    for (const colorHex of colors) {
      // Fetch color_id from the 'Colors' table using color hex code
      const [colorRows] = await connection.execute(
        "SELECT id FROM Colors WHERE color_hex = ?",
        [colorHex]
      );
      if (colorRows.length === 0) {
        throw new Error(`Color with hex code ${colorHex} not found`);
      }
      const colorId = colorRows[0].id;

      // Insert into ProductColors table
      await connection.execute(
        "INSERT INTO ProductColors (product_id, color_id) VALUES (?, ?)",
        [productId, colorId]
      );
    }

    // Step 3: Insert sizes into the 'ProductSizes' table
    for (const sizeValue of sizes) {
      // Fetch size_id from the 'Sizes' table using size value
      const [sizeRows] = await connection.execute(
        "SELECT id FROM Sizes WHERE size_name = ?",
        [sizeValue]
      );
      if (sizeRows.length === 0) {
        throw new Error(`Size ${sizeValue} not found`);
      }
      const sizeId = sizeRows[0].id;

      // Insert into ProductSizes table
      await connection.execute(
        "INSERT INTO ProductSizes (product_id, size_id) VALUES (?, ?)",
        [productId, sizeId]
      );
    }

    // Commit the transaction
    await connection.commit();

    res.status(200).json({ message: "Product added successfully" });
  } catch (error) {
    // Rollback the transaction in case of an error
    await connection.rollback();
    console.error("Error adding product:", error);
    res.status(500).json({ message: error.message });
  } finally {
    await connection.end();
  }
});
app.put("/api/admin/update/products/:productId", async (req, res) => {
  const { productId } = req.params;
  const {
    name,
    description,
    price,
    discount_percentage,
    image_url,
    category,
    brand,
    quantity,
    colors, // Array of color hex codes (e.g., ['#A0522D'])
    sizes, // Array of size values (e.g., ['9'])
  } = req.body;

  const connection = await mysql.createConnection(dbConfig);

  try {
    // Start a transaction
    await connection.beginTransaction();

    // Step 1: Update the product in the 'products' table
    await connection.execute(
      `UPDATE products 
       SET name = ?, description = ?, price = ?, discount_percentage = ?, image_url = ?, category = ?, brand = ?, quantity = ?
       WHERE id = ?`,
      [
        name,
        description,
        price,
        discount_percentage,
        image_url,
        category,
        brand,
        quantity,
        productId,
      ]
    );

    // Step 2: Remove existing color and size associations for the product
    await connection.execute("DELETE FROM ProductColors WHERE product_id = ?", [
      productId,
    ]);
    await connection.execute("DELETE FROM ProductSizes WHERE product_id = ?", [
      productId,
    ]);

    // Step 3: Insert the new colors into the 'ProductColors' table
    for (const colorHex of colors) {
      // Fetch color_id from the 'Colors' table using color hex code
      const [colorRows] = await connection.execute(
        "SELECT id FROM Colors WHERE color_hex = ?",
        [colorHex]
      );
      if (colorRows.length === 0) {
        throw new Error(`Color with hex code ${colorHex} not found`);
      }
      const colorId = colorRows[0].id;

      // Insert into ProductColors table
      await connection.execute(
        "INSERT INTO ProductColors (product_id, color_id) VALUES (?, ?)",
        [productId, colorId]
      );
    }

    // Step 4: Insert the new sizes into the 'ProductSizes' table
    for (const sizeValue of sizes) {
      // Fetch size_id from the 'Sizes' table using size value
      const [sizeRows] = await connection.execute(
        "SELECT id FROM Sizes WHERE size_name = ?",
        [sizeValue]
      );
      if (sizeRows.length === 0) {
        throw new Error(`Size ${sizeValue} not found`);
      }
      const sizeId = sizeRows[0].id;

      // Insert into ProductSizes table
      await connection.execute(
        "INSERT INTO ProductSizes (product_id, size_id) VALUES (?, ?)",
        [productId, sizeId]
      );
    }

    // Commit the transaction
    await connection.commit();

    res.status(200).json({ message: "Product updated successfully" });
  } catch (error) {
    // Rollback the transaction in case of an error
    await connection.rollback();
    console.error("Error updating product:", error);
    res.status(500).json({ message: error.message });
  } finally {
    await connection.end();
  }
});

app.delete("/api/admin/delete/products/:productId", async (req, res) => {
  const { productId } = req.params;

  const connection = await mysql.createConnection(dbConfig);

  try {
    // Start a transaction
    await connection.beginTransaction();

    // Delete colors and sizes associated with the product
    await connection.execute("DELETE FROM ProductColors WHERE product_id = ?", [
      productId,
    ]);
    await connection.execute("DELETE FROM ProductSizes WHERE product_id = ?", [
      productId,
    ]);

    // Delete the product
    await connection.execute("DELETE FROM products WHERE id = ?", [productId]);

    // Commit the transaction
    await connection.commit();

    res.status(200).json({ message: "Product deleted successfully" });
  } catch (error) {
    await connection.rollback();
    console.error("Error deleting product:", error);
    res.status(500).json({ message: "Failed to delete product" });
  } finally {
    await connection.end();
  }
});

app.get("/test", (req, res) => {
  res.status(200).send("Test route is working");
});

app.listen(port, () => {
  console.log(`Server is running on port ${port}`);
});
