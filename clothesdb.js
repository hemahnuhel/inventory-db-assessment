// DATABASE & COLLECTIONS


use inventory_system;

db.createCollection("roles");
db.createCollection("users");
db.createCollection("categories");
db.createCollection("products");
db.createCollection("orders");

// INSERT DATA

// Roles
db.roles.insertMany([
  { _id: 1, role_name: "admin" },
  { _id: 2, role_name: "user" }
]);

// Users
db.users.insertMany([
  { _id: 1, full_name: "Alice Manager", email: "alice@clothingx.com", role_id: 1 },
  { _id: 2, full_name: "Bob Shopper", email: "bob@gmail.com", role_id: 2 }
]);

// Categories
db.categories.insertMany([
  { _id: 1, category_name: "Tops", description: "T-Shirts and Shirts" },
  { _id: 2, category_name: "Bottoms", description: "Jeans, Trousers, and Skirts" }
]);

// Products
db.products.insertMany([
  { 
    _id: 1,
    product_name: "Vintage Graphic Tee",
    price: 25.00,
    size: "medium",
    quantity: 50,
    category_id: 1,
    created_by: 1
  },
  {
    _id: 2,
    product_name: "Slim Fit Jeans",
    price: 60.00,
    size: "small",
    quantity: 20,
    category_id: 2,
    created_by: 1
  },
  {
    _id: 3,
    product_name: "Oversized Hoodie",
    price: 45.00,
    size: "large",
    quantity: 15,
    category_id: 1,
    created_by: 1
  }
]);

// Orders (Bob orders 1 Tee and 1 Jeans)
db.orders.insertOne({
  _id: 1,
  user_id: 2,
  status: "pending",
  items: [
    { product_id: 1, quantity: 1 },
    { product_id: 2, quantity: 1 }
  ],
  created_at: new Date()
});

// OPERATIONS

// 1. Query all products
db.products.find();

// 2. Query all orders
db.orders.find();

// 3. Update order status to approved
db.orders.updateOne(
  { _id: 1 },
  { $set: { status: "approved" } }
);

// 4. Delete a product (example: Slim Fit Jeans)
db.products.deleteOne({ _id: 2 });

// LOOKUPS (Equivalent of Joins)

// Orders + Users (Who bought what)
db.orders.aggregate([
  {
    $lookup: {
      from: "users",
      localField: "user_id",
      foreignField: "_id",
      as: "customer_details"
    }
  }
]);

// Products + Categories (Category info)
db.products.aggregate([
  {
    $lookup: {
      from: "categories",
      localField: "category_id",
      foreignField: "_id",
      as: "category_info"
    }
  }
]);

// Orders + Products + Users (Full order view)
db.orders.aggregate([
  {
    $unwind: "$items"
  },
  {
    $lookup: {
      from: "products",
      localField: "items.product_id",
      foreignField: "_id",
      as: "product_info"
    }
  },
  {
    $lookup: {
      from: "users",
      localField: "user_id",
      foreignField: "_id",
      as: "user_info"
    }
  },
  {
    $project: {
      _id: 1,
      status: 1,
      created_at: 1,
      "user_info.full_name": 1,
      "product_info.product_name": 1,
      "product_info.size": 1,
      "items.quantity": 1
    }
  }
]);
