<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.AgroDealer" %>
<%@ page import="com.ads.agropay.persistence.views.Town" %>
<%@ page import="java.util.List" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus
  Date: 09/06/2016
  Time: 7:59 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    Long agroDealerId = Long.valueOf(request.getParameter("agroDealerId"));
    AgroDealer agroDealer = ConsoleApplicationCore.getInstance().getAgroDealerResource().getAgroDealerById(agroDealerId).getPayload();
    List<Town> towns = ConsoleApplicationCore.getInstance().getTownResource().getAllTowns().getPayload().getValues();

    pageContext.setAttribute("agroDealer", agroDealer);
    pageContext.setAttribute("widgetWidth", 47);
    pageContext.setAttribute("towns", towns);

%>

<!DOCTYPE html>
<html>
<title>W3.CSS</title>
<link rel="stylesheet" href="http://www.w3schools.com/lib/w3.css">
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <link rel="stylesheet" href="table/css/style.css" type="text/css"/>

</head>
<style>

    * {
        margin: 0;
        padding: 0;
    }

    body {
        font-family: Georgia, serif;
        font-size: 20px;
        font-style: italic;
        font-weight: normal;
        letter-spacing: normal;
        background: #ffffff;
    }

    #content {
        background-color: #fff;
        width: 750px;
        padding: 40px;
        margin: 0 auto;
        border-left: 30px solid #1D81B6;
        border-right: 1px solid #ddd;
        -moz-box-shadow: 0px 0px 16px #aaa;
    }

    .head {
        font-family: Helvetica, Arial, Verdana;
        text-transform: uppercase;
        font-weight: bold;
        font-size: 12px;
        font-style: normal;
        letter-spacing: 3px;
        color: #888;
        border-bottom: 3px solid #f0f0f0;
        padding-bottom: 10px;
        margin-bottom: 10px;
    }

    .head a {
        color: #47b429;
        text-decoration: none;
        float: right;
        text-shadow: 1px 1px 1px #888;
    }

    .head a:hover {
        color: #f0f0f0;
    }

    #content h1 {
        font-family: "Trebuchet MS", sans-serif;
        color: #88ccca;
        font-weight: normal;
        font-style: normal;
        font-size: 56px;
        text-shadow: 1px 1px 1px #aaa;
    }

    #content h2 {
        font-family: "Trebuchet MS", sans-serif;
        font-size: 34px;
        font-style: normal;
        background-color: #f0f0f0;
        margin: 40px 0px 30px -40px;
        padding: 0px 40px;
        clear: both;
        float: left;
        width: 100%;
        color: #aaa;
        text-shadow: 1px 1px 1px #fff;
    }

    table {
        border-collapse: separate;
        border-spacing: 0;
        color: #4a4a4d;
        font: 14px/1.4 "Helvetica Neue", Helvetica, Arial, sans-serif;
    }

    th,
    td {
        padding: 10px 15px;
        vertical-align: middle;
    }

    thead {
        background: #357219;
        background: linear-gradient(#308f28, #115025);
        color: #fff;
        font-size: 11px;
        text-transform: uppercase;
    }

    th:first-child {
        border-top-left-radius: 5px;
        text-align: left;
    }

    th:last-child {
        border-top-right-radius: 5px;
    }

    tbody tr:nth-child(even) {
        background: #f0f0f2;
    }

    td {
        border-bottom: 1px solid #cecfd5;
        border-right: 1px solid #cecfd5;
    }

    td:first-child {
        border-left: 1px solid #cecfd5;
    }

    .metric-title {
        color: #395870;
        display: block;
    }

    .text-offset {
        color: #7c7c80;
        font-size: 12px;
    }

    .metric-rating,
    .metric-score {
        text-align: center;
    }

    .score-description {
        text-align: left;
    }

    .item-multiple {
        display: block;
    }

    tfoot {
        text-align: right;
    }

    tfoot tr:last-child {
        background: #f0f0f2;
        color: #395870;
        font-weight: bold;
    }

    tfoot tr:last-child td:first-child {
        border-bottom-left-radius: 5px;
    }

    tfoot tr:last-child td:last-child {
        border-bottom-right-radius: 5px;
    }

</style>

<body class="w3-container">
<!--<h2>&nbsp;</h2>-->
<p>&nbsp;</p>
<div class="w3-card-4" style="width:100%;">

    <header class="w3-container w3-green">
        <h1>${agroDealer.organizationName} Scorecard</h1>
    </header>
    <div class="w3-container">
        <table>
            <thead>
            <tr>
                <th scope="col">Category</th>
                <th scope="col">Rating</th>
                <th scope="col">Score</th>
                <th scope="col">Comment</th>
            </tr>
            </thead>
            <tbody>
            <tr>
                <td>
                    <strong class="metric-title">Sales</strong>
                </td>
                <td class="metric-rating">Average</td>
                <td class="metric-score">45</td>
                <td class="score-description">K0 - K200,000 per month reveneue negative to 0% profit margin (peak and
                    low season)
                    Does not measure profit
                </td>
            </tr>
            <tr>
                <td>
                    <strong class="metric-title">Customer traffic</strong>
                </td>
                <td class="metric-rating">Average</td>
                <td class="metric-score">48</td>
                <td class="score-description">Off-season: 20-80 customers per month Peak season: 20 - 100 customers per
                    month
                </td>
            </tr>
            <tr>
                <td>
                    <strong class="metric-title">Customer care</strong>
                </td>
                <td class="metric-rating">Excellent</td>
                <td class="metric-score">100</td>
                <td class="score-description">Maintains and uses a customer tracking record.
                    Good customer care provides on the spot technical advice, market information
                    and proactively travels to visit customers to maintain business relationships
                </td>
            </tr>
            <tr>
                <td>
                    <strong class="metric-title">Shop branding</strong>
                </td>
                <td class="metric-rating">Average</td>
                <td class="metric-score">45</td>
                <td class="score-description">No visible signs of branding but understands the importance of branding
                </td>
            </tr>
            <tr>
                <td>
                    <strong class="metric-title">Product range and volume available for sale</strong>
                </td>
                <td class="metric-rating">Average</td>
                <td class="metric-score">30</td>
                <td class="score-description">Small quantities of one or two products (maize seed, fertilizer)
                    Seasonal - stocks shelves once - but inventory does not revolve
                    Do not use stock cards
                    Tie up majority capital on maize seed sales (e.g. FRA)
                </td>
            </tr>
            <tr>
                <td>
                    <strong class="metric-title">Product display</strong>
                </td>
                <td class="metric-rating">Average</td>
                <td class="metric-score">45</td>
                <td class="score-description">Products just sitting on shelf with
                    * no price tags
                    * no labels
                    * shop is unkept and unclean
                    not well ventilated, dark, without proper storage facilities
                    but has dedicated SME retailer shop (not mixed with groceries)
                </td>
            </tr>
            <tr>
                <td>
                    <strong class="metric-title">Sales promotions</strong>
                </td>
                <td class="metric-rating">Average</td>
                <td class="metric-score">35</td>
                <td class="score-description">Does not conduct promotions - but participate in other people's
                    promotions
                </td>
            </tr>
            <tr>
                <td>
                    <strong class="metric-title"> Demos, Field Days, Input fairs</strong>
                </td>
                <td class="metric-rating">Average</td>
                <td class="metric-score">35</td>
                <td class="score-description">Does not conduct does attend input fairs, field days and demos - but does
                    not see the benefits that these events can bring to their business
                </td>
            </tr>
            <tr>
                <td>
                    <strong class="metric-title">Business Linkages</strong>
                </td>
                <td class="metric-rating">Excellent</td>
                <td class="metric-score">95</td>
                <td class="score-description">Agro dealer maintains a good work relationship with supply chain actors
                    and has formal agreements that are functional with input suppliers for all products sold
                    Can access loans from the banks, and lending institutions (e.g. CEEC)
                </td>
            </tr>
            <tr>
                <td>
                    <strong class="metric-title">Record keeping and accounting</strong>
                </td>
                <td class="metric-rating">Average</td>
                <td class="metric-score">40</td>
                <td class="score-description">Keeps records - but not up to date, and does not use them for business
                    decision making purposes
                    Price their products, but does not see it in the profit
                    No Bank accounts
                </td>
            </tr>
            </tbody>
            <tfoot>
            <tr>
                <td colspan="2">Total</td>
                <td>518/1100</td>
                <td>&nbsp;</td>
            </tr>
            </tfoot>
        </table>
    </div>
</div>
<script>
    //alert("Improve me, the Scorecard, visually for release 1.0");
</script>

</body>
</html>
