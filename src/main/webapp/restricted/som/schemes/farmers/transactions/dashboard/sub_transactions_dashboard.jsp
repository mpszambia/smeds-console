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

    String[] monthName = {"January", "February",
            "March", "April", "May", "June", "July",
            "August", "September", "October", "November",
            "December"};
    Calendar cal = Calendar.getInstance();
    String month = monthName[cal.get(Calendar.MONTH)];
    pageContext.setAttribute("month", month);
    String pageColor = "#e6f5fb";
    pageContext.setAttribute("pageColor", pageColor);


%>
<style>
    .dhx_chart_title {
        padding-left: 3px
    }

</style>

<body onload="loadCharts();" style="background-color:${pageColor};">

<div id="refresh" style="margin-top:0; margin-left:0;">
    <img style="border:1px solid #a4bed4;"
         onclick="refreshCharts();"
         onmousedown="buttonDown(this);changeBackColor(this,true);"
         onmouseup="buttonUp(this);
         changeBackColor(this,false);"
         src="<c:url value="/images/icons/refresh.png"/>"
         alt="refresh the charts"
         width="24"
         height="24">
</div>

<%--first row of charts here--%>
<div id="global_transactions_chart_container" style="width:97%;height:90%;background-color:#fff6ac;
border:1px solid #A4BED4;float:left;margin-right:10px;margin-left:10px;margin-bottom: 20px;"></div>
<script type="text/javascript">


    var dhxModuleLayout, dhxLayoutCenter;
    var dhtmlxWin;

    var provinceDataUrl = '<c:url value="province_stock_levels_data.jsp"/>';
    var locationDataUrl = '<c:url value="location_stock_levels_data.jsp"/>';

    var searchProvince = 5;
    var searchLocation = 1;
    var searchProduct = 1;

    var volumeChart, completedPercentageChart, fulfilledChart, overSpillChart, regDisChart, cicoChart, wiwoChart;
    var locationVolumeChart, globalTransactionsChart, yearVolumeChart, provinceVolumeChart;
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
        loadGlobalTransactionsChart();
    }

    function refreshCharts() {
        loadGlobalTransactionsChart();
        loadDistrictFarmerRegisterCountChart();
        loadMaleAndFemaleCountChart();

    }

    function loadGlobalTransactionsChart() {
        if (globalTransactionsChart) {
            globalTransactionsChart.destructor();
        }
        globalTransactionsChart = new dhtmlXChart({
            view: "bar",
            width: 60,
            container: "global_transactions_chart_container",
            value: "#volume#",
            color: "#64FE2E",
            radius: 0,
            label: "#volume#",
            tooltip: "Retail Transactions",

            item: {
                borderColor: "#ffffff",
                color: "#000000"
            },
            line: {
                color: "#ff9900",
                width: 3
            },


            xAxis: {
                title: "Input Transactions",
                template: "#province#",
                lines: true

            },

            yAxis: {
                start: 0,
                end: 200,
                step: 10,
                title: "&nbsp;&nbsp;Units",
                lines: true
            }


        });

        //globalTransactionsChart.attachEvent("onItemClick", );
        globalTransactionsChart.load("<c:url value="transactions_data.jsp" />", "xml");
    }


</script>

</body>
</html>