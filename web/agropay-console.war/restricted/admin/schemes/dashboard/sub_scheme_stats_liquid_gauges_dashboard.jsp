<%--
  Mobile Payment Solutions.
  User: marcus
  Date: Nov 28, 2010
  Time: 3:33:35 PM
  Purpose:
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<html>
<head lang="en">
    <meta charset="UTF-8">
    <title></title>
    <script src="<c:url value="/javascript/d3js/d3.v3.min.js"/>" language="JavaScript"></script>
    <script src="<c:url value="/javascript/d3js/liquidFillGauge.js"/>"></script>
    <style>
        .liquidFillGaugeText {
            font-family: Helvetica;
            font-weight: bold;
        }
    </style>
</head>
<body style="display: block; width:95%;height:96%;background-color:#fff6ac;
border:1px solid #A4BED4;float:left;margin-right:10px;margin-left:10px;margin-bottom: 15px;">

<table border="0">
    <tr>
        <td>
            <center>
                <svg id="schemeFarmerCountGauge" width="100%"
                     onclick="schemeFarmerCountGauge.update(NewValue());loadCategoryBarChart(this.id);"></svg>
            </center>
        </td>
        <td>
            <center>
                <svg id="registeredFarmersGauge" width="100%"
                     onclick="registeredFarmersGauge.update(NewValue());loadCategoryBarChart(this.id);"></svg>
            </center>
        </td>
        <td>
            <center>
                <svg id="issuedVouchersGauge" width="100%"
                     onclick="issuedVouchersGauge.update(NewValue());loadCategoryBarChart(this.id);"></svg>
            </center>
        </td>
        <td>
            <center>
                <svg id="redeemedVouchersGauge" width="100%" alignment-baseline="central"
                     onclick="redeemedVouchersGauge.update(NewValue());loadCategoryBarChart(this.id);"></svg>
            </center>
        </td>
        <td>
            <center>
                <svg id="purchaseTransactionCountGauge" width="100%"
                     onclick="purchaseTransactionCountGauge.update(NewValue());loadCategoryBarChart(this.id);"></svg>
            </center>
        </td>
        <td>
            <center>
                <svg id="purchaseTransactionValueGauge" width="100%"
                     onclick="purchaseTransactionValueGauge.update(NewValue());loadCategoryBarChart(this.id);"></svg>
            </center>
        </td>
    </tr>
    <tr style=" width: inherit; font-family: Verdana; font-size: smaller; text-align: center">
        <td width="16%">Farmer Target<br>(Estimate)</td>
        <td width="16%">Registered Farmers<br>(Actual)</td>
        <td width="16%">Issued<br>Vouchers</td>
        <td width="16%">Redeemed<br>Vouchers</td>
        <td width="16%">Purchases<br>(Count)</td>
        <td width="16%">Purchases<br>(Value)</td>
    </tr>
</table>

<script language="JavaScript">

    /*Start the farmer gauges charts*/

    var schemeFarmerCountConfig = liquidFillGaugeDefaultSettings();
    schemeFarmerCountConfig.circleThickness = 0.1;
    schemeFarmerCountConfig.circleColor = "#6DA398";
    schemeFarmerCountConfig.textColor = "#0E5144";
    schemeFarmerCountConfig.waveTextColor = "#6DA398";
    schemeFarmerCountConfig.waveColor = "#246D5F";
    schemeFarmerCountConfig.textVertPosition = 0.5;
    schemeFarmerCountConfig.waveAnimateTime = 5000;
    schemeFarmerCountConfig.waveHeight = 0.1;
    schemeFarmerCountConfig.waveAnimate = true;
    schemeFarmerCountConfig.waveCount = 1;
    schemeFarmerCountConfig.waveOffset = 0.25;
    schemeFarmerCountConfig.textSize = 0.8;
    schemeFarmerCountConfig.minValue = 3000;
    schemeFarmerCountConfig.maxValue = 1600000;
    schemeFarmerCountConfig.displayPercent = false;

    var schemeFarmerCountGauge = loadLiquidFillGauge("schemeFarmerCountGauge", 1600000, schemeFarmerCountConfig);

    /*This gauge comes in with no configuration*/
    var registeredFarmersGauge = loadLiquidFillGauge("registeredFarmersGauge", 55);

    var issuedVouchersConfig = liquidFillGaugeDefaultSettings();
    issuedVouchersConfig.circleColor = "#FF7777";
    issuedVouchersConfig.textColor = "#FF4444";
    issuedVouchersConfig.waveTextColor = "#FFAAAA";
    issuedVouchersConfig.waveColor = "#FFDDDD";
    issuedVouchersConfig.circleThickness = 0.1;
    issuedVouchersConfig.textVertPosition = 0.2;
    issuedVouchersConfig.waveAnimateTime = 1000;

    var issuedVouchersGauge = loadLiquidFillGauge("issuedVouchersGauge", 28, issuedVouchersConfig);


    var redeemedVouchersConfig = liquidFillGaugeDefaultSettings();
    redeemedVouchersConfig.circleColor = "#D4AB6A";
    redeemedVouchersConfig.textColor = "#553300";
    redeemedVouchersConfig.waveTextColor = "#805615";
    redeemedVouchersConfig.waveColor = "#AA7D39";
    redeemedVouchersConfig.circleThickness = 0.1;
    redeemedVouchersConfig.textVertPosition = 0.2;
    redeemedVouchersConfig.waveAnimateTime = 1000;
    var redeemedVouchersGauge = loadLiquidFillGauge("redeemedVouchersGauge", 10.1, redeemedVouchersConfig);


    var purchaseTransactionCountConfig = liquidFillGaugeDefaultSettings();
    purchaseTransactionCountConfig.textVertPosition = 0.8;
    purchaseTransactionCountConfig.waveAnimateTime = 5000;
    purchaseTransactionCountConfig.waveHeight = 0.15;
    purchaseTransactionCountConfig.waveAnimate = true;
    purchaseTransactionCountConfig.waveOffset = 0.25;
    purchaseTransactionCountConfig.valueCountUp = false;
    purchaseTransactionCountConfig.displayPercent = false;

    var purchaseTransactionCountGauge = loadLiquidFillGauge("purchaseTransactionCountGauge", 50, purchaseTransactionCountConfig);

    var purchaseTransactionValueConfig = liquidFillGaugeDefaultSettings();
    purchaseTransactionValueConfig.circleThickness = 0.15;
    purchaseTransactionValueConfig.circleColor = "#808015";
    purchaseTransactionValueConfig.textColor = "#555500";
    purchaseTransactionValueConfig.waveTextColor = "#FFFFAA";
    purchaseTransactionValueConfig.waveColor = "#AAAA39";
    purchaseTransactionValueConfig.textVertPosition = 0.8;
    purchaseTransactionValueConfig.waveAnimateTime = 1000;
    purchaseTransactionValueConfig.waveHeight = 0.05;
    purchaseTransactionValueConfig.waveAnimate = true;
    purchaseTransactionValueConfig.waveRise = false;
    purchaseTransactionValueConfig.waveHeightScaling = false;
    purchaseTransactionValueConfig.waveOffset = 0.25;
    purchaseTransactionValueConfig.textSize = 0.75;
    purchaseTransactionValueConfig.waveCount = 3;
    purchaseTransactionValueConfig.displayPercent = false;


    var purchaseTransactionValueGauge = loadLiquidFillGauge("purchaseTransactionValueGauge", 60740.40, purchaseTransactionValueConfig);

    /*End the farmer gauges charts*/

    function NewValue() {
        if (Math.random() > .5) {
            return Math.round(Math.random() * 100);
        } else {
            return (Math.random() * 100).toFixed(1);
        }
    }

    function loadCategoryBarChart(category) {
        parent.loadCategoryBarChart(category);
    }
</script>
</body>
</html>