<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!doctype html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>SMEDS · SME Digital Services</title>
    <meta name="description" content="SMEDS runs schemes from enrolment to payment: beneficiaries registered and verified, cards issued, SME retailers serving them locally, and payments and reports for every sponsor."/>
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

    <main class="wrap hero" id="top">
        <div class="hero-text">
            <p class="kicker">Digital ecosystem operations platform · Lusaka, Zambia</p>
            <h1>Run programmes that reach people, from enrolment to payment.</h1>
            <p class="lead">SMEDS registers and verifies beneficiaries, issues their cards, lets local SME retailers serve them at the point of sale, and pays for inputs and produce, with one record every sponsor can trust.</p>
        </div>

    </main>

    <section class="record" aria-label="Track record">
        <div class="wrap record-inner">
            <p class="record-title">Track record · since 2009</p>
            <div class="figures">
                <div class="figure"><p class="n">45,000+</p><p class="l">beneficiaries served</p><p class="s">in digital voucher schemes, 2017/18 and 2018/19</p></div>
                <div class="figure"><p class="n">K120 million+</p><p class="l">in inputs redeemed</p><p class="s">in digital voucher schemes, 2017/18 and 2018/19</p></div>
                <div class="figure"><p class="n">1,500+</p><p class="l">co-operatives served</p><p class="s">in digital voucher schemes, 2017/18</p></div>
                <div class="figure"><p class="n">130+</p><p class="l">retail and buying points</p><p class="s">2018&ndash;2021</p></div>
            </div>
        </div>
    </section>

    <footer class="foot">
        <div class="wrap foot-inner">
            <span>A platform of Mobile Payment Solutions Ltd</span>
            <span>Suite 6, 13 Reedbuck Road, Kabulonga, Lusaka</span>
            <span class="push">[CONTACT EMAIL] · [PHONE]</span>
        </div>
    </footer>
</div>
</body>
</html>
