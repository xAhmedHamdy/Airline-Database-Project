const API_CONFIG = {
  BASE_URL: window.location.href.split(/[?#]/)[0].replace(/\/[^\/]*$/, ""),
  DASHBOARD_URL: "https://YOUR-DASHBOARD.com/api/events",
  USE_MOCK: {
    searchFlights: false,   // needs search_flights.php
    getSeats:      false,   // needs get_seats.php
    createBooking: false,   // needs create_booking.php
    payBooking:    false,    // still fake (no PHP file yet)
    getTicket:    false,    // still fake (no PHP file yet)
    getBooking:  false,    // still fake (no PHP file yet)
    login:         true,    // still fake (no PHP file yet)
    getDeals:      true,    // still fake (no PHP file yet)
    subscribe:     true,    // still fake (no PHP file yet)
    dashboard:     true     // still fake (only prints in the console)
  },
  ENDPOINTS: {
    searchFlights: "/search_flights.php",            // POST -> list of flights
    getSeats:      "/get_seats.php?flight_id={id}",  // GET  -> unavailable seats
    createBooking: "/create_booking.php",            // POST -> saves booking in DATABASE
    payBooking:    "/payments.php",                  // POST -> takes payment
   getTicket:     "/get_ticket.php?booking_id={id}",
getBooking:    "/get_ticket.php?booking_id={id}",               // GET  -> find a booking by its number
    login:         "/auth/login",                    // POST -> checks email + password
    getDeals:      "/deals",                         // GET  -> list of deals
    subscribe:     "/subscribers"                    // POST -> saves an email for offers
  }
};
/* ---------- One helper that sends every request ---------- */
async function request(method, path, body) {
  const response = await fetch(API_CONFIG.BASE_URL + path, {
    method: method,
    headers: {
      "Content-Type": "application/json"
    },
    body: body ? JSON.stringify(body) : undefined
  });
  if (!response.ok) {
    // show the real message sent by the PHP file (if there is one)
    let message = "Server error: " + response.status;
    try {
      const data = await response.json();
      if (data && data.error) message = data.error;
    } catch (e) { /* the answer was not JSON, keep the default message */ }
    throw new Error(message);
  }
  return response.json();
}
/* ==========================================================
   The 5 functions used by the website (app.js calls these)
   ========================================================== */
// 1) Search flights
// Expected answer: array of flights (see mock below for the shape)
async function searchFlights(search) {
  if (API_CONFIG.USE_MOCK.searchFlights) return mockFlights(search);
  return request("POST", API_CONFIG.ENDPOINTS.searchFlights, search);
}

// 2) Get the seats that are already taken for one flight
// Expected answer: { unavailable: ["A1", "B2"] }
async function getSeats(flightId) {
  if (API_CONFIG.USE_MOCK.getSeats) return { unavailable: ["A1", "A2", "C3", "D4", "E4", "F6", "B6", "A7"] };
  return request("GET", API_CONFIG.ENDPOINTS.getSeats.replace("{id}", flightId));
}
// 3) Create the booking
async function createBooking(booking) {
  if (API_CONFIG.USE_MOCK.createBooking) {
    const id = "FLY-" + Math.floor(1000 + Math.random() * 9000);
    mockBookings[id] = booking;               // remember it (fake database)
    return { bookingId: id };
  }
  return request("POST", API_CONFIG.ENDPOINTS.createBooking, booking);
}
// 4) Pay for the booking
async function payBooking(payment) {
  if (API_CONFIG.USE_MOCK.payBooking) return { paid: true };
  return request("POST", API_CONFIG.ENDPOINTS.payBooking, payment);
}
// 5) Get the final ticket
async function getTicket(bookingId, booking) {
  if (API_CONFIG.USE_MOCK.getTicket) return mockTicket(bookingId, booking);
  return request("GET", API_CONFIG.ENDPOINTS.getTicket.replace("{id}", bookingId));
}
/* ==========================================================
   DASHBOARD: send events (search, booking, payment...)
   so the admin dashboard can show live numbers.
   ========================================================== */
async function sendToDashboard(eventName, data) {
  if (API_CONFIG.USE_MOCK.dashboard) {
    console.log("[dashboard event]", eventName, data);
    return;
  }
  try {
    // CONNECT DASHBOARD: your dashboard receives the event here
    await fetch(API_CONFIG.DASHBOARD_URL, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ event: eventName, data: data, time: new Date().toISOString() })
    });
  } catch (error) {
    console.warn("Dashboard not reachable:", error); // the website keeps working
  }
}

/* ==========================================================
   MOCK DATA (fake flights, used only when its switch is true)
   ========================================================== */
function mockFlights(search) {
  const from = splitAirport(search.from);
  const to = splitAirport(search.to);

  const airlines = [
    { name: "Nile Air",      price: 210, stops: 0, minutes: 210, refundable: true  },
    { name: "Gulf Wings",    price: 435, stops: 0, minutes: 195, refundable: false },
    { name: "Sky Horizon",   price: 330, stops: 1, minutes: 320, refundable: true  },
    { name: "Orient Jet",    price: 280, stops: 1, minutes: 410, refundable: true  },
    { name: "Atlas Airways", price: 520, stops: 2, minutes: 600, refundable: false }
  ];

  return airlines.map(function (a, i) {
    const startHour = 6 + i * 3;
    const endMinutes = startHour * 60 + a.minutes;
    return {
      id: "F" + (i + 1),
      flightNo: "FL" + (100 + i * 17),
      airline: a.name,
      fromCode: from.code, fromCity: from.city,
      toCode: to.code,     toCity: to.city,
      date: search.departDate,
      departTime: formatTime(startHour * 60),
      arriveTime: formatTime(endMinutes % 1440),
      durationMin: a.minutes,
      stops: a.stops,
      price: a.price,
      refundable: a.refundable
    };
  });
}

function splitAirport(text) {
  const safeText = String(text || "").trim();
  if (!safeText) return { city: "", code: "" };
  const match = safeText.match(/^(.*)\((\w{3})\)/);
  if (match) return { city: match[1].trim(), code: match[2].toUpperCase() };
  return { city: safeText, code: safeText.slice(0, 3).toUpperCase() };
}

function formatTime(totalMinutes) {
  const h = String(Math.floor(totalMinutes / 60)).padStart(2, "0");
  const m = String(totalMinutes % 60).padStart(2, "0");
  return h + ":" + m;
}

/* ==========================================================
   MORE API FUNCTIONS: sign in, find booking, deals
   ========================================================== */
// 6) Sign in
// Expected answer: { name: "Noura", email: "noura@example.com", token: "..." }
async function login(email, password) {
  if (API_CONFIG.USE_MOCK.login) {
    if (password.length < 4) throw new Error("Wrong password");   // fake check
    return { name: email.split("@")[0], email: email, token: "fake-token" };
  }
  const user = await request("POST", API_CONFIG.ENDPOINTS.login, { email: email, password: password });
  localStorage.setItem("token", user.token);   // use it later in request() above
  return user;
}
// 7) Find a booking by its number (Manage booking page)
async function getBooking(bookingId) {
  if (API_CONFIG.USE_MOCK.getBooking) {
    if (!mockBookings[bookingId]) throw new Error("Not found");
    return mockTicket(bookingId, mockBookings[bookingId]);
  }
  return request("GET", API_CONFIG.ENDPOINTS.getBooking.replace("{id}", bookingId));
}
// 8) Deals list
// Expected answer: array of { city, code, country, price, tag, image }
// image = path of a photo inside the images folder (if the file is missing, a colored card shows)
async function getDeals() {
  if (API_CONFIG.USE_MOCK.getDeals) {
    return [
      { city: "Dubai",  code: "DXB", country: "United Arab Emirates", price: 499, tag: "Popular destination", image: "images/dubai.jpg" },
      { city: "Tokyo",  code: "NRT", country: "Japan",                price: 649, tag: "Best deals",          image: "images/tokyo.jpg" },
      { city: "London", code: "LHR", country: "United Kingdom",       price: 610, tag: "City break",          image: "images/london.jpg" },
      { city: "Paris",  code: "CDG", country: "France",               price: 580, tag: "Great value",         image: "images/paris.jpg" }
    ];
  }
  return request("GET", API_CONFIG.ENDPOINTS.getDeals);
}
/* ---------- Fake database (lives only until you refresh the page) ---------- */
const mockBookings = {};
function mockTicket(bookingId, booking) {
  return {
    bookingId: bookingId,
    passenger: booking.passengerName,
    from: booking.flight.fromCode,
    to: booking.flight.toCode,
    fromCity: booking.flight.fromCity,
    toCity: booking.flight.toCity,
    date: booking.flight.date,
    time: booking.flight.departTime,
    gate: "B2",
    seats: booking.seats.join(", "),
    flightNo: booking.flight.flightNo,
    cabin: booking.cabin
  };
}
// 9) Save an email for offers
async function subscribeEmail(email) {
  if (API_CONFIG.USE_MOCK.subscribe) return { saved: true };
  return request("POST", API_CONFIG.ENDPOINTS.subscribe, { email: email });
}
