<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Flyra | Book your flight</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="style.css">
</head>
<body class="theme-genesis">

  <!-- =============== HEADER =============== -->
  <header class="topbar">
    <!-- Any link with data-page="..." opens that page (see app.js) -->
    <a class="logo" href="#" data-page="search">Flyra<span>.</span></a>
    <nav class="nav">
      <a href="#" data-page="search">Flights</a>
      <a href="#" data-page="deals">Deals</a>
      <a href="#" data-page="manage">Manage booking</a>
      <a href="#" data-page="help">Help</a>
    </nav>
    <div class="user-area">
      <span id="userName"></span>
      <button class="btn btn-primary" onclick="window.location.href='runner.php'">make a Quiry</button> 
      <button class="btn btn-primary" onclick="window.location.href='database_mangement.php'">Database Mangement</button> 
      
    </div>
  </header>

  <!-- =============== STEPS BAR =============== -->
  <ol class="steps" id="stepsBar">
    <li data-step="search">Search</li>
    <li data-step="results">Flights</li>
    <li data-step="seats">Seats</li>
    <li data-step="payment">Payment</li>
    <li data-step="ticket">Ticket</li>
  </ol>

  <main>

    <!-- =============== PAGE 1: SEARCH =============== -->
    <section class="page" id="page-search">
      <!-- The texts inside the hero change with the style (see THEMES in app.js) -->
      <div class="hero">
        <p class="hero-eyebrow" id="heroEyebrow"></p>
        <h1 id="heroTitle"></h1>
        <p class="hero-text" id="heroText"></p>
        <button class="btn btn-primary hero-cta" id="heroCta" type="button">Start your journey</button>
      </div>

      <form class="search-card" id="searchForm">
        <h2 class="search-title">Where are you flying?</h2>
        <div class="trip-types">
          <label><input type="radio" name="tripType" value="Round trip" checked> Round trip</label>
          <label><input type="radio" name="tripType" value="One way"> One way</label>
          <label><input type="radio" name="tripType" value="Multi city"> Multi city</label>
        </div>

        <div class="search-grid">
          <label class="field">From
            <input type="text" id="from" list="airports" placeholder="Cairo (CAI)" required>
          </label>
          <label class="field">To
            <input type="text" id="to" list="airports" placeholder="Dubai (DXB)" required>
          </label>
          <label class="field">Depart
            <input type="date" id="departDate" required>
          </label>
          <label class="field">Return
            <input type="date" id="returnDate">
          </label>
          <label class="field">Travelers
            <select id="travelers">
              <option value="1">1 Passenger</option>
              <option value="2">2 Passengers</option>
              <option value="3">3 Passengers</option>
              <option value="4">4 Passengers</option>
            </select>
          </label>
          <label class="field">Class
            <select id="cabin">
              <option>Economy</option>
              <option>Business</option>
              <option>First</option>
            </select>
          </label>
          <button class="btn btn-primary btn-big" type="submit">Search flights</button>
        </div>

        <!-- Airport suggestions. LATER: fill this list from your API/database -->
        <datalist id="airports">
          <option value="Cairo (CAI)">
          <option value="Dubai (DXB)">
          <option value="Riyadh (RUH)">
          <option value="Istanbul (IST)">
          <option value="London (LHR)">
          <option value="Paris (CDG)">
          <option value="New York (JFK)">
        </datalist>
      </form>

      <div class="perks">
        <div><strong>Best price</strong><span>Compare many airlines</span></div>
        <div><strong>24/7 support</strong><span>We are here to help</span></div>
        <div><strong>Secure booking</strong><span>Your data is protected</span></div>
        <div><strong>Flexible options</strong><span>Change with ease</span></div>
      </div>

      <!-- Destinations (filled from getDeals) + offer card -->
      <div class="dest-grid">
        <div id="destList"></div>

        <form class="offer-card" id="offerForm">
          <h3>Exclusive offers</h3>
          <p>Sign up and get up to</p>
          <b>20% OFF</b>
          <p>on your next booking.</p>
          <div class="offer-form">
            <input type="email" id="offerEmail" placeholder="Enter your email" required>
            <button class="btn" type="submit">Send</button>
          </div>
          <p id="offerMsg"></p>
        </form>
      </div>

      <!-- CHANGE: put your partner airlines here -->
      <div class="airline-strip">
        <span>Nile Air</span><span>Gulf Wings</span><span>Sky Horizon</span>
        <span>Orient Jet</span><span>Atlas Airways</span>
      </div>
    </section>

    <!-- =============== PAGE 2: RESULTS =============== -->
    <section class="page" id="page-results" hidden>
      <div class="results-layout">

        <!-- Filters -->
        <aside class="filters">
          <h3>Filter by</h3>

          <div class="filter-box">
            <h4>Stops</h4>
            <label><input type="checkbox" class="f-stops" value="0"> Direct</label>
            <label><input type="checkbox" class="f-stops" value="1"> 1 stop</label>
            <label><input type="checkbox" class="f-stops" value="2"> 2+ stops</label>
          </div>

          <div class="filter-box">
            <h4>Airlines</h4>
            <div id="airlineFilters"></div>
          </div>

          <div class="filter-box">
            <h4>Max price: $<span id="priceLabel">1000</span></h4>
            <input type="range" id="priceRange" min="100" max="1000" step="10" value="1000">
          </div>
        </aside>

        <!-- Results list -->
        <div class="results">
          <div class="results-head">
            <h2 id="resultsCount">Flights</h2>
            <div class="sort-tabs" id="sortTabs">
              <button class="active" data-sort="recommended">Recommended</button>
              <button data-sort="fastest">Fastest</button>
              <button data-sort="cheapest">Cheapest</button>
            </div>
          </div>
          <div id="flightList"></div>
        </div>
      </div>
    </section>

    <!-- =============== PAGE 3: SEATS =============== -->
    <section class="page" id="page-seats" hidden>
      <div class="two-col">
        <div class="panel">
          <h2>Select your seat</h2>
          <p class="muted" id="seatHint"></p>

          <div class="legend">
            <span><i class="seat available"></i> Available</span>
            <span><i class="seat selected"></i> Selected</span>
            <span><i class="seat taken"></i> Unavailable</span>
          </div>

          <div class="seat-map" id="seatMap"></div>
        </div>

        <aside class="panel summary">
          <h3>Your trip</h3>
          <div id="seatSummary"></div>
          <button class="btn btn-primary btn-big" id="toPaymentBtn">Checkout</button>
          <button class="btn btn-ghost" onclick="showPage('results')">Back to flights</button>
        </aside>
      </div>
    </section>

    <!-- =============== PAGE 4: PAYMENT =============== -->
    <section class="page" id="page-payment" hidden>
      <div class="two-col">
        <div class="panel">
          <h2>Payment method</h2>

          <div class="methods" id="methods">
            <label class="method"><input type="radio" name="method" value="Visa card" checked> Visa card</label>
            <label class="method"><input type="radio" name="method" value="Mastercard"> Mastercard</label>
            <label class="method"><input type="radio" name="method" value="PayPal"> PayPal</label>
          </div>

          <div class="form-grid">
            <label class="field full">Card holder name
              <input type="text" id="cardName" placeholder="Noura Emad">
            </label>
            <label class="field full">Card number
              <input type="text" id="cardNumber" inputmode="numeric" placeholder="0000 0000 0000 0000">
            </label>
            <label class="field">Expiry date
              <input type="text" id="cardExpiry" placeholder="MM/YY">
            </label>
            <label class="field">CVV
              <input type="password" id="cardCvv" inputmode="numeric" maxlength="4" placeholder="***">
            </label>
          </div>
          <p class="error" id="payError"></p>
        </div>

        <aside class="panel summary">
          <h3>Payment details</h3>
          <div id="paymentSummary"></div>
          <button class="btn btn-primary btn-big" id="payBtn">Pay now</button>
          <button class="btn btn-ghost" onclick="showPage('seats')">Back to seats</button>
        </aside>
      </div>
    </section>

    <!-- =============== PAGE 5: TICKET =============== -->
    <section class="page" id="page-ticket" hidden>
      <div class="ticket-wrap">
        <h2>Booking confirmed</h2>
        <p class="muted" id="ticketNote"></p>

        <div class="ticket" id="ticketBox"></div>

        <div class="ticket-actions">
          <button class="btn btn-ghost" onclick="showPage('search')">Back to home</button>
          <!-- LATER: replace with a real PDF link from your server -->
          <button class="btn btn-primary" onclick="window.print()">Download e-ticket</button>
        </div>
      </div>
    </section>

    <!-- =============== PAGE: DEALS =============== -->
    <section class="page" id="page-deals" hidden>
      <h2>Deals</h2>
      <p class="muted">Pick a deal and we fill the search for you.</p>
      <div class="deals-grid" id="dealsList"></div>
    </section>

    <!-- =============== PAGE: MANAGE BOOKING =============== -->
    <section class="page" id="page-manage" hidden>
      <div class="ticket-wrap">
        <h2>Manage booking</h2>
        <p class="muted">Enter your booking number to see your ticket.</p>
        <form class="manage-form" id="manageForm">
          <input type="text" id="bookingNumber" placeholder="FLY-1234" required>
          <button class="btn btn-primary" type="submit">Find booking</button>
        </form>
        <p class="error" id="manageError"></p>
        <div class="ticket" id="manageBox" hidden></div>
      </div>
    </section>

    <!-- =============== PAGE: HELP =============== -->
    <section class="page" id="page-help" hidden>
      <div class="help-wrap">
        <h2>Help</h2>
        <details>
          <summary>How do I book a flight?</summary>
          <p>Search for your trip, choose a flight, pick your seat, then pay. Your ticket appears right away.</p>
        </details>
        <details>
          <summary>How do I find my booking?</summary>
          <p>Open Manage booking and enter your booking number. It looks like FLY-1234.</p>
        </details>
        <details>
          <summary>Can I get a refund?</summary>
          <p>It depends on the flight. Look for the Refundable label on each flight card.</p>
        </details>
        <!-- CHANGE: put your real support email here -->
        <p class="muted">Still need help? Write to support@yourwebsite.com</p>
      </div>
    </section>

  </main>

  <!-- =============== SIGN IN WINDOW =============== -->
  <dialog id="signInDialog">
    <form id="signInForm">
      <h3>Sign in</h3>
      <label class="field">Email
        <input type="email" id="loginEmail" placeholder="you@example.com" required>
      </label>
      <label class="field">Password
        <input type="password" id="loginPassword" placeholder="At least 4 characters" required>
      </label>
      <p class="error" id="loginError"></p>
      <button class="btn btn-primary btn-big" type="submit">Sign in</button>
      <button class="btn btn-ghost btn-big" type="button" id="closeSignIn">Cancel</button>
    </form>
  </dialog>

  <div class="loader" id="loader" hidden>Loading...</div>

  <!-- STYLE PICKER: delete this block when you have chosen your favorite style.
       Then set that style in <body class="theme-..."> and in applyTheme() at the bottom of app.js -->
  <label class="theme-picker">Home style
    <select id="themeSelect">
      <option value="genesis">Genesis</option>
      <option value="skytrip">SkyTrip</option>
      <option value="airp">Air-P</option>
    </select>
  </label>

  <!-- Order matters: api.js first, then app.js -->
  <script src="js/api.js"></script>
  <script src="js/app.js"></script>
</body>
</html>
