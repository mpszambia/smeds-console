<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="java.util.Calendar" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <%

        response.addHeader("Expires", "-1");
        response.addHeader("Pragma", "no-cache");
        response.setContentType("text/html");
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
    <script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.js" />"></script>
    <script src="<c:url value="/javascript/scripts.js" />"></script>
    <link rel="STYLESHEET" type="text/css" href="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.css"/>"/>
    <style>
        .dhx_chart_title {
            padding-left: 3px
        }
    </style>
</head>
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
<%--first row of charts here--%>
<div id="volume_chart_container"
     style="width:45%;height:45%;background-color:#fff6ac; border:1px solid #A4BED4;float:left;margin-right:20px;margin-bottom: 20px;"></div>
<div id="monthly_volume_chart_container"
     style="width:45%;height:45%;background-color:#fff6ac; border:1px solid #A4BED4;float:left;margin-right:20px;margin-bottom: 20px;"></div>
<div id="province_volume_chart_container" style="width:90%;height:45%;background-color:#fff6ac;
border:1px solid #A4BED4;float:left;margin-right:10px;margin-left:10px;margin-bottom: 20px;"></div>

<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhtmlxWin;

    var receiptVolumeChart, provinceVolumeChart, yearVolumeChart;
    var dhxToolbar, dhxFilterToolbar;
    var month = "${month}";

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
        loadCurrentMonthPurchasesChart();
        loadProvinceVolumeChart();
        loadMonthlyPurchaseVolumeChart();
    }

    /*New Chart for receipt volume*/
    function loadCurrentMonthPurchasesChart() {
        if (receiptVolumeChart) {
            receiptVolumeChart.destructor();
        }
        receiptVolumeChart = new dhtmlXChart({
            view: "bar",
            width: 60,
            container: "volume_chart_container",
            value: "#totalVolume#",
            label: "#totalVolume#",
            tooltip: "#totalVolume#",
            item: {
                borderColor: "#ffffff",
                color: "#000000"
            },
            line: {
                color: "#ff9900",
                width: 3
            },
            xAxis: {
                title: month + " Purchases",
                template: "#purchaseDate#",
                lines: true
            },

            yAxis: {
                start: 0,
                end: 500,
                step: 50,
                title: "&nbsp;&nbsp;Items",
                lines: true
            }
        });

        receiptVolumeChart.load("<c:url value="data/current_month_purchases_volumes_data.jsp?productOwner=${productOwner}" />", "xml");
    }

    function loadProvinceVolumeChart() {
        if (provinceVolumeChart) {
            provinceVolumeChart.destructor();
        }
        provinceVolumeChart = new dhtmlXChart({
            view: "bar",
            width: 50,
            container: "province_volume_chart_container",
            value: "#volume#",
            label: "#volume#",
            color: "#336E3D",
            tooltip: "#volume#",

            item: {
                borderColor: "#ffffff",
                color: "#000000"
            },
            line: {
                color: "#ff9900",
                width: 3
            },


            xAxis: {
                title: month + " National Purchases",
                template: "#province#",
                lines: true

            },

            yAxis: {
                start: 0,
                end: 20000,
                step: 5000,
                title: "&nbsp;&nbsp;Volume",
                lines: true
            }
        });

        provinceVolumeChart.load("<c:url value="data/provinces_volume_data.jsp" />", "xml");
    }

    function loadMonthlyPurchaseVolumeChart() {
        if (yearVolumeChart) {
            yearVolumeChart.destructor();
        }
        yearVolumeChart = new dhtmlXChart({
            view: "bar",
            width: 60,
            container: "monthly_volume_chart_container",
            value: "#totalYearVolume#",
            label: "#totalYearVolume#",
            tooltip: "#totalYearVolume#",
            item: {
                borderColor: "#ffffff",
                color: "#000000"
            },
            line: {
                color: "#ff9900",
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

        yearVolumeChart.load("<c:url value="data/monthly_purchase_volumes_data.jsp?productOwner=${productOwner}" />", "xml");
    }

    function setupInnerLayout() {
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxModuleLayout.cells("a").hideHeader();
        dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");
        setupModuleContentPane(dhxLayoutCenter);
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("a").setWidth(1200);
        layout.cells("b").hideHeader();

    }


</script>
</body>
</html>