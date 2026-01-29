const express = require("express");
const cors = require("cors");
const fs = require("fs").promises;
const path = require("path");

const app = express();
const PORT = process.env.PORT || 5001;

// Path to our "database" file
const BOOKINGS_FILE = path.join(__dirname, "data", "bookings.json");

// Middleware
app.use(cors({
    origin: ['http://localhost', 'http://127.0.0.1', 'http://localhost:8000'],
    methods: ['GET', 'POST', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization']
}));

app.use(express.json());

// Log all requests
app.use((req, res, next) => {
    console.log(`${new Date().toLocaleTimeString()} ${req.method} ${req.path}`);
    next();
});

// Helper function to read bookings from file
async function readBookings() {
    try {
        // Check if file exists
        try {
            await fs.access(BOOKINGS_FILE);
        } catch {
            // File doesn't exist, create it with empty array
            await fs.writeFile(BOOKINGS_FILE, JSON.stringify([]));
            return [];
        }
        
        // Read and parse file
        const data = await fs.readFile(BOOKINGS_FILE, "utf8");
        
        // Handle empty file
        if (!data.trim()) {
            return [];
        }
        
        return JSON.parse(data);
    } catch (error) {
        console.error("Error reading bookings:", error);
        return [];
    }
}

// Helper function to save bookings to file
async function saveBookings(bookings) {
    try {
        await fs.writeFile(BOOKINGS_FILE, JSON.stringify(bookings, null, 2));
    } catch (error) {
        console.error("Error saving bookings:", error);
        throw error;
    }
}

// Initialize bookings file on startup
async function initializeBookingsFile() {
    try {
        await readBookings();
        console.log("📁 Bookings database initialized");
    } catch (error) {
        console.error("Error initializing bookings file:", error);
    }
}

// Welcome route
app.get("/", (req, res) => {
    res.json({ 
        message: "🎸 Welcome to Crystal Axis API!",
        version: "1.0.0",
        endpoints: {
            test: "/api/test",
            bookings: "/api/bookings",
            stats: "/api/bookings/stats"
        }
    });
});

// Test route
app.get("/api/test", (req, res) => {
    res.json({
        success: true,
        message: "API is working! 🚀",
        timestamp: new Date().toISOString()
    });
});

// GET all bookings
app.get("/api/bookings", async (req, res) => {
    try {
        const bookings = await readBookings();
        
        res.json({
            success: true,
            count: bookings.length,
            bookings: bookings
        });
    } catch (error) {
        console.error("Error in GET /api/bookings:", error);
        res.status(500).json({
            success: false,
            error: "Failed to retrieve bookings"
        });
    }
});

// POST create new booking
app.post("/api/bookings", async (req, res) => {
    try {
        console.log("Received booking data:", req.body);
        
        const { name, email, phone, event_type, event_date, venue, details } = req.body;
        
        // Validate required fields
        if (!name || !email || !phone || !event_type || !details) {
            return res.status(400).json({
                success: false,
                error: "Please provide all required fields: name, email, phone, event_type, details"
            });
        }
        
        // Read existing bookings
        const bookings = await readBookings();
        
        // Calculate next ID
        const nextId = bookings.length > 0 
            ? Math.max(...bookings.map(b => b.id)) + 1 
            : 1;
        
        // Create new booking
        const newBooking = {
            id: nextId,
            name: name.trim(),
            email: email.trim(),
            phone: phone.trim(),
            event_type: event_type,
            event_date: event_date ? event_date.trim() : "Not specified",
            venue: venue ? venue.trim() : "Not specified",
            details: details.trim(),
            status: "pending",
            created_at: new Date().toISOString(),
            updated_at: new Date().toISOString()
        };
        
        // Add to bookings
        bookings.push(newBooking);
        
        // Save to file
        await saveBookings(bookings);
        
        console.log("✅ New booking created:", newBooking.id, "-", newBooking.name);
        console.log("📧 Would send confirmation email to:", newBooking.email);
        
        // Send success response
        res.status(201).json({
            success: true,
            message: "Booking created successfully",
            booking_id: newBooking.id,
            booking: newBooking
        });
        
    } catch (error) {
        console.error("Error creating booking:", error);
        res.status(500).json({
            success: false,
            error: "Failed to create booking",
            details: error.message
        });
    }
});

// GET booking stats
app.get("/api/bookings/stats", async (req, res) => {
    try {
        const bookings = await readBookings();
        
        // Calculate stats
        const stats = {
            total: bookings.length,
            by_status: {},
            by_event_type: {},
            recent: 0
        };
        
        // Count by status and event type
        bookings.forEach(booking => {
            // Count by status
            stats.by_status[booking.status] = (stats.by_status[booking.status] || 0) + 1;
            
            // Count by event type
            stats.by_event_type[booking.event_type] = (stats.by_event_type[booking.event_type] || 0) + 1;
            
            // Count recent bookings (last 7 days)
            const bookingDate = new Date(booking.created_at);
            const sevenDaysAgo = new Date();
            sevenDaysAgo.setDate(sevenDaysAgo.getDate() - 7);
            
            if (bookingDate >= sevenDaysAgo) {
                stats.recent++;
            }
        });
        
        res.json({
            success: true,
            stats: stats
        });
        
    } catch (error) {
        console.error("Error getting stats:", error);
        res.status(500).json({
            success: false,
            error: "Failed to get stats"
        });
    }
});

// GET single booking by ID
app.get("/api/bookings/:id", async (req, res) => {
    try {
        const bookingId = parseInt(req.params.id);
        const bookings = await readBookings();
        const booking = bookings.find(b => b.id === bookingId);
        
        if (!booking) {
            return res.status(404).json({
                success: false,
                error: "Booking not found"
            });
        }
        
        res.json({
            success: true,
            booking: booking
        });
        
    } catch (error) {
        console.error("Error getting booking:", error);
        res.status(500).json({
            success: false,
            error: "Failed to get booking"
        });
    }
});

// Health check endpoint
app.get("/api/health", (req, res) => {
    res.json({
        success: true,
        status: "healthy",
        timestamp: new Date().toISOString(),
        uptime: process.uptime()
    });
});

// 404 handler
app.use((req, res) => {
    console.log(`404: Route not found - ${req.method} ${req.path}`);
    res.status(404).json({
        success: false,
        error: `Route not found: ${req.method} ${req.path}`,
        availableRoutes: [
            "GET  /",
            "GET  /api/test",
            "GET  /api/bookings",
            "POST /api/bookings",
            "GET  /api/bookings/stats",
            "GET  /api/bookings/:id",
            "GET  /api/health"
        ]
    });
});

// Global error handler
app.use((err, req, res, next) => {
    console.error("Unhandled error:", err);
    res.status(500).json({
        success: false,
        error: "Internal server error",
        message: err.message
    });
});

// Start server
async function startServer() {
    // Initialize bookings file
    await initializeBookingsFile();
    
    app.listen(PORT, () => {
        console.log(`
    ╔════════════════════════════════════════╗
    ║        🎸 CRYSTAL AXIS API            ║
    ║        Server is rocking!             ║
    ║                                        ║
    ║    🌐 http://localhost:${PORT}         ║
    ║    📡 Port: ${PORT}                     ║
    ║    🕒 ${new Date().toLocaleTimeString()}  ║
    ╚════════════════════════════════════════╝
        `);
        
        console.log("\n📡 Available endpoints:");
        console.log("   GET  /                    - Welcome message");
        console.log("   GET  /api/test           - Test endpoint");
        console.log("   GET  /api/bookings       - Get all bookings");
        console.log("   POST /api/bookings       - Create booking");
        console.log("   GET  /api/bookings/stats - Get statistics");
        console.log("   GET  /api/bookings/:id   - Get single booking");
        console.log("   GET  /api/health         - Health check");
        console.log("\n📁 Data file: data/bookings.json");
    });
}

// Handle startup errors
startServer().catch(error => {
    console.error("Failed to start server:", error);
    process.exit(1);
});

// Handle graceful shutdown
process.on('SIGINT', () => {
    console.log('\n🛑 Shutting down server...');
    process.exit(0);
});

process.on('SIGTERM', () => {
    console.log('\n🛑 Shutting down server...');
    process.exit(0);
});