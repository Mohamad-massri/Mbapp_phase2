const express = require("express");
const cors = require("cors");
const bodyParser = require("body-parser");
const mysql = require("mysql2");
const bcrypt = require("bcrypt");

const app = express();
app.use(cors());
app.use(bodyParser.json());

const db = mysql.createConnection({
  host: "localhost",
  user: "root",
  password: "",
  database: "mbapp",
});

db.connect((err) => {
  if (err) {
    console.error("MySQL Connection Error:", err);
    throw err;
  }
  console.log("MySQL Connected...");
});

app.post("/api/signup", async (req, res) => {
  const { username, password } = req.body;
  if (!username || !password)
    return res.status(400).json({ message: "Username and password required" });

  try {
    const hashedPassword = await bcrypt.hash(password, 10);
    const sql = "INSERT INTO users (username, password) VALUES (?, ?)";
    db.query(sql, [username, hashedPassword], (err, result) => {
      if (err) {
        if (err.code === "ER_DUP_ENTRY")
          return res.status(400).json({ message: "Username already exists" });
        console.error("Signup DB Error:", err);
        return res
          .status(500)
          .json({ message: err.sqlMessage, code: err.code });
      }
      res.json({ message: "User registered", userId: result.insertId });
    });
  } catch (e) {
    console.error("Signup Hash Error:", e);
    res.status(500).json({ message: "Server error" });
  }
});

app.post("/api/login", (req, res) => {
  const { username, password } = req.body;
  if (!username || !password)
    return res.status(400).json({ message: "Username and password required" });

  const sql = "SELECT * FROM users WHERE username = ?";
  db.query(sql, [username], async (err, result) => {
    if (err) {
      console.error("Login DB Error:", err);
      return res.status(500).json({ message: "Database error" });
    }
    if (result.length === 0)
      return res.status(401).json({ message: "User not found, please signup" });

    try {
      const isValid = await bcrypt.compare(password, result[0].password);
      if (!isValid)
        return res.status(401).json({ message: "Invalid password" });
      res.json({ message: "Login successful", userId: result[0].id });
    } catch (e) {
      console.error("Login Compare Error:", e);
      res.status(500).json({ message: "Server error" });
    }
  });
});

app.get("/api", (req, res) => {
  db.query("SELECT * FROM animals", (err, result) => {
    if (err) {
      console.error("Animals DB Error:", err);
      return res.status(500).send(err);
    }
    res.json(result);
  });
});

app.get("/api/favorites/:userId", (req, res) => {
  const userId = req.params.userId;
  const sql =
    "SELECT a.* FROM favorites f JOIN animals a ON f.animal_id = a.id WHERE f.user_id = ?";
  db.query(sql, [userId], (err, result) => {
    if (err) {
      console.error("Favorites DB Error:", err);
      return res.status(500).send(err);
    }
    res.json(result);
  });
});

app.post("/api/favorites", (req, res) => {
  const { userId, animalId } = req.body;
  const sql = "INSERT INTO favorites (user_id, animal_id) VALUES (?, ?)";
  db.query(sql, [userId, animalId], (err, result) => {
    if (err) {
      console.error("Add Favorite DB Error:", err);
      return res.status(500).send(err);
    }
    res.json({ message: "Favorite added", result });
  });
});

app.delete("/api/favorites/:userId/:animalId", (req, res) => {
  const { userId, animalId } = req.params;
  const sql = "DELETE FROM favorites WHERE user_id = ? AND animal_id = ?";
  db.query(sql, [userId, animalId], (err, result) => {
    if (err) {
      console.error("Remove Favorite DB Error:", err);
      return res.status(500).send(err);
    }
    res.json({ message: "Favorite removed", result });
  });
});

app.listen(5000, () => {
  console.log("Server running on port 5000");
});
