<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="java.util.Calendar" %>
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
<head>
    <meta http-equiv="cache-control" content="no-store"/>
    <meta http-equiv="expires" content="Tue, 01 Jan 1980 1:00:00 GMT"/>
    <meta http-equiv="pragma" content="no-cache"/>
</head>
<script src="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.js" />"></script>
<link rel="STYLESHEET" type="text/css" href="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.css"/>"/>
<script src="<c:url value="/javascript/scripts.js" />"></script>
<link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
<%

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    String[] monthName = {"January", "February",
            "March", "April", "May", "June", "July",
            "August", "September", "October", "November",
            "December"};
    Calendar cal = Calendar.getInstance();
    String month = monthName[cal.get(Calendar.MONTH)];
    pageContext.setAttribute("month", month);
    String pageColor = "#e6f5fb";
    pageContext.setAttribute("pageColor", pageColor);
    pageContext.setAttribute("productOwner", currentUser.getOrganizationId());

%>
<style>
    .dhx_chart_title {
        padding-left: 3px
    }

</style>

<body onload="loadCharts();" style="background-color:${pageColor};">

<div id="refresh" style="margin-top:0; margin-left:0;">
    <img style="border:1px solid #a4bed4;"
         onclick="loadCharts();"
         onmousedown="buttonDown(this);changeBackColor(this,true);"
         onmouseup="buttonUp(this);
         changeBackColor(this,false);"
         src="<c:url value="/images/icons/refresh.png"/>"
         alt="refresh the charts"
         width="24"
         height="24">
</div>


<div id="chart2" style="display: block; width:45%;height:45%;background-color:#ffffaa;
border:1px solid #A4BED4;float:left;margin-right:10px;margin-left:10px;margin-bottom: 20px;"></div>
<div id="chart1" style="display: block; width:45%;height:45%;background-color:#ffffaa;
border:1px solid #A4BED4;float:left;margin-right:10px;margin-left:10px;margin-bottom: 20px;"></div>
<%--first row of charts here--%>
<div id="monthly_volume_chart_container" style="width:92%;height:45%;background-color:#ffffaa;
border:1px solid #A4BED4;float:left;margin-right:10px;margin-left:10px;margin-bottom: 20px;"></div>
<script type="text/javascript">


    var dhxModuleLayout, dhxLayoutCenter;
    var dhtmlxWin;

    var salesVolumesDataUrl = '<c:url value="data/contract_sales_volumes_data.jsp?agroDealerId=${param.agroDealerId}&contractId=${param.contractId}"/>';
    var orderVolumesDataUrl = '<c:url value="data/contract_order_volumes_data.jsp?agroDealerId=${param.agroDealerId}&contractId=${param.contractId}"/>';

    var searchProvince = 5;
    var searchLocation = 1;
    var searchProduct = 1;

    var volumeChart, completedPercentageChart, fulfilledChart, overSpillChart, regDisChart, cicoChart, wiwoChart;
    var locationVolumeChart, salesVolumesChart, yearVolumeChart, orderVolumeChart;
    var dhxToolbar, dhxFilterToolbar;
    var month = "${month}";
    var salesVolumesPieChart, orderVolumesPieChart;

    function changeBackColor(element, state) {
        if (state) {
            element.style.backgroundColor = '#fff2a6';
        } else {
            element.style.backgroundColor = '${pageColor}';

        }
    }

    /**
     *
     */
    function loadCharts() {
        loadSalesVolumePieChart();
        loadOrderVolumePieChart();
        loadMonthlyPurchaseVolumeChart()
    }

    function loadSalesVolumePieChart() {
        if (salesVolumesPieChart) {
            salesVolumesPieChart.destructor();
        }
        salesVolumesPieChart = new dhtmlXChart({
            view: "pie",
            container: "chart1",
            value: "#qty#",
            color: "#color#",
            label: "#classification#",
            pieInnerText: "#qty#",
            shadow: 0
        });
        salesVolumesPieChart.load(salesVolumesDataUrl, "xml");
    }

    function loadOrderVolumePieChart() {
        if (orderVolumesPieChart) {
            orderVolumesPieChart.destructor();
        }
        orderVolumesPieChart = new dhtmlXChart({
            view: "pie",
            container: "chart2",
            value: "#qty#",
            color: "#color#",
            label: "#classification#",
            pieInnerText: "#qty#",
            shadow: 0
        });
        orderVolumesPieChart.load(orderVolumesDataUrl, "xml");
    }

    function loadMonthlyPurchaseVolumeChart() {
        if (yearVolumeChart) {
            yearVolumeChart.destructor();
        }
        yearVolumeChart = new dhtmlXChart({
            view: "line",
            width: 60,
            container: "monthly_volume_chart_container",
            value: "#totalYearVolume#",
            label: "#totalYearVolume#",
            tooltip: "#totalYearVolume#",

            item: {
                borderColor: "#1293f8",
                color: "#ffffff"
            },
            line: {
                color: "#1293f8",
                width: 3
            },
            xAxis: {
                title: "Monthly Purchases",
                template: "#purchaseMonth#",
                lines: true
            },

            yAxis: {
                start: 0,
                end: 1000,
                step: 100,
                title: "&nbsp;&nbsp;Items",
                lines: true
            }
        });

        yearVolumeChart.load("<c:url value="data/monthly_purchase_volumes_data.jsp?productOwner=${productOwner}&productId=${param.productId}" />", "xml");
    }


</script>

</body>
</html>