
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.views.Commodity" %>
<%@ page import="java.util.Calendar" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>

    <%--@TODO - Make this page allow a user to select between crops, using a drop down list or a tab--%>
    <title>No Context</title>
    <script src="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.js" />"></script>
    <%--<script src="<c:url value="/javascript/scripts.js" />"></script>--%>
    <link rel="STYLESHEET" type="text/css" href="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.css"/>"/>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <%
        String value = request.getParameter("locationId");
        String[] values = value.split("@");
        String locationId = values[0];
        String commodityId = values[1];
        Location location = ConsoleApplicationCore.getInstance().getLocationResource().getLocation(Long.parseLong(locationId)).getPayload();
        Commodity commodity = ConsoleApplicationCore.getInstance().getCommoditiesResource().getById(Long.parseLong(commodityId)).getPayload();
        pageContext.setAttribute("location", location);
        String[] monthName = {"January", "February",
                "March", "April", "May", "June", "July",
                "August", "September", "October", "November",
                "December"};
        Calendar cal = Calendar.getInstance();
        String month = monthName[cal.get(Calendar.MONTH)];
        pageContext.setAttribute("month", month);
        pageContext.setAttribute("commodity", commodity);


    %>

    <style>
        .dhx_chart_title {
            padding-left: 3px
        }

        .infotable {
            border-right: 5px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
            background-color: #F7F7FF;
            table-layout: fixed;
        }

        .infotableborder {
            border-left: 1px #9CBEE7 solid;
            border-right: 1px #9CBEE7 solid;
            border-top: 1px #9CBEE7 solid;
            border-bottom: 1px #9CBEE7 solid;
        }

        .contexticon {
            border-right: 1px #9CBEE7 solid;
        }
    </style>

</head>
<body onload="loadAnnualProductionChart();"
      background="<c:url value="/images/body_white.gif"/>"
      marginwidth="0"
      marginheight="0">

<br>
<%--adjacent--%>
<div id="annual_production_chart_container" style=" display: block; width:90%;height:45%;background-color:#ffffff;border:1px solid #A4BED4;float:left;margin-left: 20px;"></div>
<div id="month_production_chart_container" style=" display: block; width:90%;height:45%;background-color:#ffffff;border:1px solid #A4BED4;float:left;margin-left: 20px;"></div>
<script type="text/javascript">

    var annualProductionChart;
    var monthProductionChart;
    var month = "${month}";

    function loadAnnualProductionChart() {
        if (annualProductionChart) {
            annualProductionChart.destructor();
        }
        annualProductionChart = new dhtmlXChart({
            view: "bar",
            width: 60,
            container: "annual_production_chart_container",
            value: "#sales#",
            color: "#99feb9",
            radius: 0,
            label: "#sales#",
            tooltip: "#sales#",

            item: {
                borderColor: "#ffffff",
                color: "#000000"
            },
            line: {
                color: "#ff9900",
                width: 3
            },

            xAxis: {
                title: "Monthly ${commodity.commodityName} Purchases at ${location.locationName} ",
                template: "#month#",
                lines: true

            },

            yAxis: {
                start: 0,
                end: 100000,
                step: 20000,
                title: "&nbsp;&nbsp;Units",
                lines: true
            },

            legend:{
                values:[
                    {text:"Type A",color:"#58dccd"},
                    {text:"Type B",color:"#a7ee70"},
                    {text:"Type C",color:"#36abee"}
                ],
                valign:"middle",
                width:20,
                layout:"y"
            }

        });
        annualProductionChart.load("<c:url value="data/annual_purchases_data.jsp?locationId=${location.locationId}&productId=${commodity.commodityId}"/>", "xml");
        annualProductionChart.attachEvent("onItemClick", loadMonthProductionChart);

    }

    function loadMonthProductionChart(selection) {
        if (monthProductionChart) {
            monthProductionChart.destructor();
        }
        monthProductionChart = new dhtmlXChart({
            view: "line",
            width: 20,
            container: "month_production_chart_container",
            value: "#sales#",
            color: "#64FE2E",
            radius: 0,
            label: "#sales#",
            tooltip: "#sales#",

            item: {
                borderColor: "#ffffff",
                color: "#000000"
            },
            line: {
                color: "#6966ff",
                width: 3
            },


            xAxis: {
                title: "Daily ${commodity.commodityName} Purchases at ${location.locationName} ",
                template: "#saleDay#",
                lines: true

            },

            yAxis: {
                start: 0,
                end: 30000,
                step: 5000,
                title: "&nbsp;&nbsp;Units",
                lines: true
            }
        });
        monthProductionChart.load("<c:url value="data/month_purchases_data.jsp?selection="/>"+selection, "xml");
    }

</script>

</body>
</html>
