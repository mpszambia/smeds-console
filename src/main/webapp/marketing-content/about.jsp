<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!doctype html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>About SMEDS · SME Digital Services</title>
    <link rel="icon" type="image/svg+xml" href="<c:url value="/images/icons/smeds-mark.svg"/>">
    <link rel="preconnect" href="https://fonts.googleapis.com"/>
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin/>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet"/>
    <link rel="stylesheet" href="<c:url value="/marketing-content/site.css"/>"/>
</head>
<body>
<div class="site">
    <header class="bar">
        <div class="wrap bar-inner">
            <a class="brand" href="<c:url value="/"/>">
                <span class="mark"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 12h3l2-5 4 10 2-5h7"/></svg></span>
                <span class="brand-text"><span class="brand-name">SMEDS</span><span class="brand-sub">SME Digital Services</span></span>
            </a>
            <nav class="topnav" aria-label="Main">
                <a href="<c:url value="/marketing-content/about.jsp#services"/>">What SMEDS does</a>
                <a href="<c:url value="/marketing-content/about.jsp#how"/>">How it works</a>
                <a href="<c:url value="/marketing-content/about.jsp#who"/>">Who uses SMEDS</a>
                <a href="<c:url value="/marketing-content/about.jsp#contact"/>">Contact us</a>
            </nav>
            <a class="btn-red" href="<c:url value="/login.jsp"/>">Sign in</a>
        </div>
    </header>

    <main class="about">
        <section class="wrap" id="services">
            <h1>About SMEDS</h1>
            <p class="intro">The platform behind subsidy, outgrower and credit schemes, for organisations that serve people through local businesses.</p>
        </section>

        <section class="wrap">
            <h2>What SMEDS does</h2>
            <div class="cards">
                <div class="card"><h3>Schemes and beneficiaries</h3><p>Enrol individuals and groups, verify identity once, and keep every scheme's membership, contributions and entitlements in one place.</p></div>
                <div class="card"><h3>Cards and POS terminals</h3><p>Physical or online cards, looked up by card, NRC or mobile number on terminals that work where connectivity is thin.</p></div>
                <div class="card"><h3>Inputs and produce</h3><p>SME retailers stock and redeem inputs and buy produce; stock moves, loading orders and deliveries are tracked to each outlet.</p></div>
                <div class="card"><h3>Payments and reporting</h3><p>Vouchers approved and paid in schedules, with a full trail from each transaction to each sponsor's report.</p></div>
            </div>
        </section>

        <section class="wrap" id="how">
            <h2>How it works</h2>
            <div class="steps how-steps" aria-label="One programme, one record">
                <p class="steps-title">One programme, one record</p>
                <div class="step"><span>1</span><div><p class="t">Sponsor sets up a scheme</p><p class="d">Inputs, credit, contributions and who may take part</p></div></div>
                <div class="step"><span>2</span><div><p class="t">Beneficiaries are enrolled and verified</p><p class="d">NRC, photo and fingerprint checked at a POS terminal</p></div></div>
                <div class="step"><span>3</span><div><p class="t">SME retailers serve them locally</p><p class="d">Inputs redeemed and produce bought, card in hand</p></div></div>
                <div class="step"><span>4</span><div><p class="t">Payments and reports follow</p><p class="d">Retailers paid on approved vouchers; sponsors see every transaction</p></div></div>
            </div>
        </section>

        <section class="wrap" id="who">
            <h2>Who uses SMEDS</h2>
            <div class="cards">
                <div class="card"><h3>Scheme sponsors</h3><p>Government programmes, development partners and off-takers who fund and oversee a scheme.</p></div>
                <div class="card"><h3>Programme staff</h3><p>Run enrolment, approvals, stock and payments from the web console.</p></div>
                <div class="card"><h3>SME retailers</h3><p>Serve beneficiaries at the counter and get paid for what they supply and buy.</p></div>
                <div class="card"><h3>Beneficiaries</h3><p>Individuals and groups taking part in a scheme, identified by card, NRC or mobile number.</p></div>
            </div>
        </section>

        <section class="wrap last" id="contact">
            <h2>Contact us</h2>
            <p class="intro">Mobile Payment Solutions Ltd, Suite 6, 13 Reedbuck Road, Kabulonga, Lusaka<br/>[CONTACT EMAIL] · [PHONE]</p>
        </section>
    </main>

    <footer class="foot">
        <div class="wrap foot-inner">
            <span>A platform of Mobile Payment Solutions Ltd</span>
            <a class="push" href="<c:url value="/"/>">Back to home</a>
        </div>
    </footer>
</div>
</body>
</html>
