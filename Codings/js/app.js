/* ==========================================================
   app.js  -  the website logic (no server code here)
   Sections:
   1. State + small helpers
   2. Pages and steps bar
   3. Search
   4. Results + filters
   5. Seats
   6. Payment
   7. Ticket
   8. Menu links
   9. Deals
   10. Manage booking
   11. Home style (hero texts + colors)
   12. Offer email
   13. Start
   ========================================================== */

/* ---------- 1. STATE + HELPERS ---------- */

// Everything the user chose is saved here
const state = {
  search: {},
  flights: [],
  flight: null,
  unavailableSeats: [],
  selectedSeats: [],
  sort: "recommended",
  total: 0
};
const TAX_RATE = 0.08; // 8% tax, change it as you like

const $  = (selector) => document.querySelector(selector);
const $$ = (selector) => document.querySelectorAll(selector);

// SAFE HELPERS: if an element is missing from index.php, they print a
// warning in the Console instead of crashing the whole script.
function on(selector, eventName, handler) {
  const el = $(selector);
  if (!el) { console.warn("Missing element:", selector); return; }
  el.addEventListener(eventName, handler);
}

function setText(selector, text) {
  const el = $(selector);
  if (!el) { console.warn("Missing element:", selector); return; }
  el.textContent = text;
}

function setHTML(selector, html) {
  const el = $(selector);
  if (!el) { console.warn("Missing element:", selector); return; }
  el.innerHTML = html;
}

function getValue(selector) {
  const el = $(selector);
  if (!el) { console.warn("Missing element:", selector); return ""; }
  return el.value;
}

function showLoader(show) {
  const loader = $("#loader");
  if (loader) loader.hidden = !show;
}

function money(number) { return "$" + number.toFixed(2); }

function durationText(minutes) {
  return Math.floor(minutes / 60) + "h " + (minutes % 60) + "m";
}

/* ---------- 2. PAGES AND STEPS BAR ---------- */

const STEP_ORDER = ["search", "results", "seats", "payment", "ticket"];

function showPage(name) {
  $$(".page").forEach((page) => { page.hidden = page.id !== "page-" + name; });

  const current = STEP_ORDER.indexOf(name);
  const stepsBar = $("#stepsBar");
  if (stepsBar) stepsBar.hidden = current === -1;   // hide steps on Deals / Manage / Help
  $$("#stepsBar li").forEach((item, index) => {
    item.classList.toggle("done", index < current);
    item.classList.toggle("active", index === current);
  });

  window.scrollTo({ top: 0 });
}

/* ---------- 3. SEARCH ---------- */

// Today's date as the minimum for date inputs
const departDateInput = $("#departDate");
if (departDateInput) departDateInput.min = new Date().toISOString().split("T")[0];

on("#searchForm", "submit", async (event) => {
  event.preventDefault();

  const tripTypeInput = document.querySelector("input[name='tripType']:checked");

  state.search = {
    tripType:   tripTypeInput ? tripTypeInput.value : "",
    from:       getValue("#from"),
    to:         getValue("#to"),
    departDate: getValue("#departDate"),
    returnDate: getValue("#returnDate"),
    travelers:  Number(getValue("#travelers")),
    cabin:      getValue("#cabin")
  };

  showLoader(true);
  try {
    state.flights = await searchFlights(state.search);   // API (api.js)
    resetFilters();                                       // forget filters of the previous search
    sendToDashboard("search", state.search);              // DASHBOARD (api.js)
    buildAirlineFilters();
    renderFlights();
    showPage("results");
  } catch (error) {
    alert("Could not load flights: " + error.message);
    console.error(error);
  }
  showLoader(false);
});

/* ---------- 4. RESULTS + FILTERS ---------- */

// A new search must start with clean filters, otherwise an old filter
// (e.g. "Direct" or a low max price) can hide every new flight.
function resetFilters() {
  $$(".f-stops").forEach((box) => { box.checked = false; });
  // The price slider must always reach the most expensive flight found
  const priceEl = $("#priceRange");
  if (priceEl) {
    const top = Math.max(0, ...state.flights.map((f) => f.price));
    const max = Math.max(1000, Math.ceil(top / 10) * 10);
    priceEl.max = max;
    priceEl.value = max;
    setText("#priceLabel", max);
  }
  state.sort = "recommended";
  $$("#sortTabs button").forEach((b) => b.classList.toggle("active", b.dataset.sort === "recommended"));
}

// Make one checkbox for each airline found in the results
function buildAirlineFilters() {
  const names = [...new Set(state.flights.map((f) => f.airline))];
  setHTML("#airlineFilters", names
    .map((name) => `<label><input type="checkbox" class="f-airline" value="${name}"> ${name}</label>`)
    .join(""));

  $$(".f-airline").forEach((box) => box.addEventListener("change", renderFlights));
}

// Read the filters and return only the flights that match
function getFilteredFlights() {
  const stops    = [...$$(".f-stops:checked")].map((b) => Number(b.value));
  const airlines = [...$$(".f-airline:checked")].map((b) => b.value);
  const priceEl  = $("#priceRange");
  const maxPrice = priceEl ? Number(priceEl.value) : Infinity;

  let list = state.flights.filter((f) => {
    const stopsOk   = stops.length === 0 || stops.includes(Math.min(f.stops, 2));
    const airlineOk = airlines.length === 0 || airlines.includes(f.airline);
    return stopsOk && airlineOk && f.price <= maxPrice;
  });

  if (state.sort === "cheapest") list.sort((a, b) => a.price - b.price);
  if (state.sort === "fastest")  list.sort((a, b) => a.durationMin - b.durationMin);

  return list;
}

function renderFlights() {
  const list = getFilteredFlights();
  setText("#resultsCount", list.length + " of " + state.flights.length + " flights");

  if (state.flights.length === 0) {
    setHTML("#flightList", `<div class="empty">No flights found from ${state.search.from} to ${state.search.to} on ${state.search.departDate || "this date"}. Try another date or route.</div>`);
    return;
  }

  if (list.length === 0) {
    setHTML("#flightList", `<div class="empty">No flights match your filters. Try removing one.</div>`);
    return;
  }

  setHTML("#flightList", list.map((f) => `
    <article class="flight-card">
      <div class="airline">
        <div class="airline-badge">${f.airline.charAt(0)}</div>
        <strong>${f.airline}</strong>
        <span class="tag ${f.refundable ? "tag-green" : "tag-red"}">
          ${f.refundable ? "Refundable" : "Non refundable"}
        </span>
      </div>

      <div class="route">
        <div><b>${f.departTime}</b><small>${f.fromCity} (${f.fromCode})</small></div>
        <div class="route-line">
          <small>${durationText(f.durationMin)}</small>
          <span></span>
          <small>${f.stops === 0 ? "Non stop" : f.stops + " stop"}</small>
        </div>
        <div><b>${f.arriveTime}</b><small>${f.toCity} (${f.toCode})</small></div>
      </div>

      <div class="price-box">
        <strong>${money(f.price)}</strong>
        <small>${state.search.cabin}</small>
        <button class="btn btn-primary" onclick="chooseFlight('${f.id}')">Book now</button>
      </div>
    </article>
  `).join(""));
}

// Filters and sort tabs listeners
$$(".f-stops").forEach((box) => box.addEventListener("change", renderFlights));

on("#priceRange", "input", (event) => {
  setText("#priceLabel", event.target.value);
  renderFlights();
});

on("#sortTabs", "click", (event) => {
  if (!event.target.dataset.sort) return;
  state.sort = event.target.dataset.sort;
  $$("#sortTabs button").forEach((b) => b.classList.toggle("active", b === event.target));
  renderFlights();
});

/* ---------- 5. SEATS ---------- */

const SEAT_ROWS = 10;
const SEAT_LETTERS = ["A", "B", "C", "D", "E", "F"]; // A B C | aisle | D E F

async function chooseFlight(flightId) {
  state.flight = state.flights.find((f) => String(f.id) === String(flightId));
  state.selectedSeats = [];

  showLoader(true);
  try {
    const data = await getSeats(flightId);               // API (api.js)
    state.unavailableSeats = data.unavailable;
    renderSeatMap();
    renderSeatSummary();
    showPage("seats");
  } catch (error) {
    alert("Could not load seats. Please try again.");
    console.error(error);
  }
  showLoader(false);
}

function renderSeatMap() {
  setText("#seatHint", "Please select " + state.search.travelers + " seat(s).");

  let html = "";
  for (let row = 1; row <= SEAT_ROWS; row++) {
    html += `<div class="seat-row"><span class="row-number">${row}</span>`;
    SEAT_LETTERS.forEach((letter, index) => {
   const id = row + letter;
      let css = "available";
      if (state.unavailableSeats.includes(id)) css = "taken";
      if (state.selectedSeats.includes(id))    css = "selected";

      html += `<button class="seat ${css}" data-seat="${id}" ${css === "taken" ? "disabled" : ""}>${id}</button>`;
      if (index === 2) html += `<span class="aisle"></span>`; // space in the middle
    });
    html += `</div>`;
  }
  setHTML("#seatMap", html);
}

on("#seatMap", "click", (event) => {
  const id = event.target.dataset.seat;
  if (!id) return;

  if (state.selectedSeats.includes(id)) {
    state.selectedSeats = state.selectedSeats.filter((s) => s !== id);     // un-select
  } else if (state.selectedSeats.length < state.search.travelers) {
    state.selectedSeats.push(id);                                          // select
  } else {
    setText("#seatHint", "You can only select " + state.search.travelers + " seat(s).");
  }
  renderSeatMap();
  renderSeatSummary();
});

function calculateTotal() {
  const fare = state.flight.price * state.search.travelers;
  const tax = fare * TAX_RATE;
  return { fare, tax, total: fare + tax };
}

function renderSeatSummary() {
  const f = state.flight;
  const price = calculateTotal();
  setHTML("#seatSummary", `
    <p><b>${f.fromCode} to ${f.toCode}</b><br><small>${f.date} at ${f.departTime}</small></p>
    <div class="row"><span>Airline</span><b>${f.airline}</b></div>
    <div class="row"><span>Class</span><b>${state.search.cabin}</b></div>
    <div class="row"><span>Seats</span><b>${state.selectedSeats.join(", ") || "None yet"}</b></div>
    <div class="row total"><span>Price</span><b>${money(price.total)}</b></div>
  `);
}

on("#toPaymentBtn", "click", () => {
  if (state.selectedSeats.length !== state.search.travelers) {
    setText("#seatHint", "Please select exactly " + state.search.travelers + " seat(s) to continue.");
    return;
  }
  renderPaymentSummary();
  showPage("payment");
});

/* ---------- 6. PAYMENT ---------- */

function renderPaymentSummary() {
  const price = calculateTotal();
  state.total = price.total;
  setHTML("#paymentSummary", `
    <div class="row"><span>Tickets (${state.search.travelers})</span><b>${money(price.fare)}</b></div>
    <div class="row"><span>Tax</span><b>${money(price.tax)}</b></div>
    <div class="row total"><span>Total payment</span><b>${money(price.total)}</b></div>
  `);
}

on("#payBtn", "click", async () => {
  const name   = getValue("#cardName").trim();
  const number = getValue("#cardNumber").replace(/\s/g, "");
  const methodInput = document.querySelector("input[name='method']:checked");
  const method = methodInput ? methodInput.value : "";

  // Simple check only. Real card checking is done by your payment provider.
  if (!name || number.length < 12) {
    setText("#payError", "Please enter the card holder name and a valid card number.");
    return;
  }
  setText("#payError", "");

  const booking = {
    flight: state.flight,
    seats: state.selectedSeats,
    cabin: state.search.cabin,
    travelers: state.search.travelers,
    passengerName: name,
    total: state.total
  };

  showLoader(true);
  try {
    const created = await createBooking(booking);                       // API + DATABASE
    const payment = await payBooking({                                  // API (payment)
      bookingId: created.bookingId,
      method: method,
      amount: state.total
      // CONNECT PAYMENT: send a token from Stripe / PayPal here, not the card number
    });

    if (!payment.paid) throw new Error("Payment failed");

    sendToDashboard("booking_paid", { bookingId: created.bookingId, total: state.total });

    const ticket = await getTicket(created.bookingId, booking);         // API
    renderTicket(ticket);
    showPage("ticket");
  } catch (error) {
    setText("#payError", "Payment did not go through: " + error.message);
    console.error(error);
  }
  showLoader(false);
});

/* ---------- 7. TICKET ---------- */

function renderTicket(t) {
  setText("#ticketNote", "Booking number: " + t.bookingId);
  setHTML("#ticketBox", ticketHtml(t));
}

// Returns the ticket design (also used by the Manage booking page)
function ticketHtml(t) {
  return `
    <div class="ticket-top">
      <small>Passenger</small>
      <strong>${t.passenger}</strong>
    </div>
    <div class="ticket-route">
      <div><b>${t.from}</b><small>${t.fromCity}</small></div>
      <span class="ticket-plane">&#9992;</span>
      <div><b>${t.to}</b><small>${t.toCity}</small></div>
    </div>
    <div class="ticket-grid">
      <div><small>Date</small><b>${t.date}</b></div>
      <div><small>Time</small><b>${t.time}</b></div>
      <div><small>Gate</small><b>${t.gate}</b></div>
      <div><small>Seat</small><b>${t.seats}</b></div>
      <div><small>Flight</small><b>${t.flightNo}</b></div>
      <div><small>Class</small><b>${t.cabin}</b></div>
    </div>
    <div class="barcode"></div>
  `;
}

/* ---------- 8. MENU LINKS ---------- */

// Every link with data-page="..." opens that page
$$("[data-page]").forEach((link) => {
  link.addEventListener("click", (event) => {
    event.preventDefault();
    showPage(link.dataset.page);
  });
});

/* ---------- 9. DEALS ---------- */

// One destination card (used on the home page and on the Deals page)
function dealCard(d) {
  return `
    <article class="dest-card"
      style="--img: url('${d.image}')">

      <span class="dest-tag">${d.tag}</span>
      <h3>${d.city}</h3>
      <small>${d.country}</small>
      <p>From <b>${money(d.price)}</b> /return</p>

      <button class="btn btn-light"
        onclick="useDeal('${d.city} (${d.code})')">
        Book now
      </button>
    </article>
  `;
}

async function loadDeals() {
  const deals = await getDeals();            // API
  setHTML("#dealsList", deals.map(dealCard).join(""));
  setHTML("#destList",  deals.slice(0, 2).map(dealCard).join(""));   // first 2 on home
}

// Fill the search form with the chosen deal
function useDeal(place) {
  const toInput   = $("#to");
  const fromInput = $("#from");
  if (toInput) toInput.value = place;
  if (fromInput && !fromInput.value) fromInput.value = "Cairo (CAI)";
  showPage("search");
  if (departDateInput) departDateInput.focus();
}

/* ---------- 10. MANAGE BOOKING ---------- */

on("#manageForm", "submit", async (event) => {
  event.preventDefault();
  setText("#manageError", "");
  const manageBox = $("#manageBox");
  if (manageBox) manageBox.hidden = true;

  try {
    const number = getValue("#bookingNumber").trim().toUpperCase();
    const ticket = await getBooking(number);  // API
    setHTML("#manageBox", ticketHtml(ticket));
    if (manageBox) manageBox.hidden = false;
  } catch (error) {
    setText("#manageError", "We could not find this booking number.");
  }
});

/* ---------- 11. HOME STYLE (hero texts + colors) ---------- */

// The look itself is in style.css (.theme-genesis, .theme-skytrip, .theme-airp)
const THEMES = {
  genesis: { eyebrow: "Your journey begins here", title: "Flyra",
             text: "More than a destination, it's an experience." },
  skytrip: { eyebrow: "", title: "Connecting you to the world, effortlessly.",
             text: "Book flights with ease, compare options instantly, and reach your destination without the hassle." },
  airp:    { eyebrow: "", title: "Discover & book perfect flight today!",
             text: "Special offers to suit your plan" }
};

function applyTheme(name) {
  if (!THEMES[name]) return;
  document.body.className = "theme-" + name;
  setText("#heroEyebrow", THEMES[name].eyebrow);
  setText("#heroTitle",   THEMES[name].title);
  setText("#heroText",    THEMES[name].text);
  const select = $("#themeSelect");
  if (select) select.value = name;
}

on("#themeSelect", "change", (event) => applyTheme(event.target.value));

// If images/hero.jpg exists, hide the drawn plane (the photo replaces it)
const heroPhoto = new Image();
heroPhoto.onload = () => {
  const hero = $(".hero");
  if (hero) hero.classList.add("has-photo");
};
heroPhoto.src = "images/hero.jpg";

// "Start your journey" button: go to the search form
on("#heroCta", "click", () => {
  const form = $("#searchForm");
  if (form) form.scrollIntoView({ behavior: "smooth" });
  const fromInput = $("#from");
  if (fromInput) fromInput.focus();
});

/* ---------- 12. OFFER EMAIL ---------- */

on("#offerForm", "submit", async (event) => {
  event.preventDefault();
  try {
    const email = getValue("#offerEmail");
    await subscribeEmail(email);                    // API + DATABASE
    sendToDashboard("subscribe", { email: email });
    setText("#offerMsg", "Thank you! Your offer is on its way.");
    const emailInput = $("#offerEmail");
    if (emailInput) emailInput.value = "";
  } catch (error) {
    setText("#offerMsg", "Something went wrong. Please try again.");
  }
});

/* ---------- 13. START ---------- */

async function startDeals() {
  try {
    await loadDeals();

    console.log("Deals:",        document.querySelectorAll("#dealsList .dest-card").length);
    console.log("Destinations:", document.querySelectorAll("#destList .dest-card").length);
  } catch (error) {
    console.error("Deals loading failed:", error);
  }
}

showPage("search");
applyTheme("genesis");
startDeals();
