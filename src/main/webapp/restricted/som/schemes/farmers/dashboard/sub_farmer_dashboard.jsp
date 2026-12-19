<%@ page import="com.ads.agropay.persistence.views.Beneficiary" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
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
<script src="<c:url value="/dhtmlx_v51/dhtmlxChart_v51_std/codebase/dhtmlxchart.js" />"></script>
<link rel="STYLESHEET" type="text/css"
      href="<c:url value="/dhtmlx_v51/dhtmlxChart_v51_std/codebase/dhtmlxchart.css"/>"/>
<link rel="STYLESHEET" type="text/css"
      href="<c:url value="/dhtmlx_v51/dhtmlxChart_v51_std/codebase/fonts/font_roboto/roboto.css"/>"/>
<script src="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.js" />"></script>
<script src="<c:url value="/dhtmlx_v51/dhtmlxChart_v51_std/common/testdata.js"/>"></script>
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
    Beneficiary beneficiary = (Beneficiary) session.getAttribute(Beneficiary.class.getName());
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());

    pageContext.setAttribute("scheme", scheme);
    pageContext.setAttribute("beneficiary", beneficiary);
    pageContext.setAttribute("pageColor", pageColor);


%>
<style>
    .dhx_chart_title {
        padding-left: 3px
    }

</style>

<body onload="loadCharts();" style="background-color:#e6f5fb;">
<table>
    <tr>
        <td colspan="2">
            <img style="border:1px solid #a4bed4;"
                 onclick="loadCharts();"
                 onmousedown="buttonDown(this);changeBackColor(this,true);"
                 onmouseup="buttonUp(this);
         changeBackColor(this,false);"
                 src="<c:url value="/images/icons/refresh.png"/>"
                 alt="refresh the charts"
                 width="24"
                 height="24"></td>
    </tr>
    <%
        if(scheme.isCommodityPurchaseScheme()){
    %>
    <tr>
        <td>Productivity</td>
    </tr>
    <tr>
        <td>
            <div id="commodity_sales_chart_container" style="width:800px;height:250px;background-color:#ffffff;border:1px solid #A4BED4;"></div>
        </td>
    </tr>
    <%
        }
        if(scheme.isInputPurchaseScheme()){
    %>
    <tr>
        <td>Expenditure</td>
    </tr>
    <tr>
        <td>
            <div id="input_purchases_chart_container" style="width:800px;height:250px;background-color:#ffffff;border:1px solid #A4BED4;"></div>
        </td>
    </tr>
    <%
        }
    %>
</table>


<%--adjacent--%>

</body>

<script type="text/javascript">


    var dhxModuleLayout, dhxLayoutCenter;
    var dhtmlxWin;

    var commoditySalesDataUrl = '<c:url value="data/farmer_commodity_sales_data.jsp"/>';
    var inputPurchasesDataUrl = '<c:url value="data/farmer_input_purchases_data.jsp"/>';
    var monthly_transaction_datasetUrl = '<c:url value="data/farmer_financial_data.jsp?data=monthly"/>';
    var transaction_summary_datasetUrl = '<c:url value="data/farmer_financial_data.jsp?data=summary&scheme=NONE"/>';

    var searchProvince = 5;
    var searchLocation = 1;
    var searchProduct = 1;

    var expenditureChart, incomeChart, schemeActivityChart, financialPerformanceSummaryPieChart,
        transactionsSummaryPieChart;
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

        try {
            //loadFinancialPerformanceSummaryChart();
            if(${scheme.isCommodityPurchaseScheme()}){
                loadAgricultureActivityChart('${beneficiary.beneficiaryId}');
            }

            if(${scheme.isInputPurchaseScheme()}){
                loadFinancialActivityChart('${beneficiary.beneficiaryId}');
            }
            //loadSchemeActivityChart('${beneficiary.beneficiaryId}}');
        } catch (err) {
            alert(err.message);
        }
    }


    function loadFinancialPerformanceSummaryChart() {

        if (financialPerformanceSummaryPieChart) {
            financialPerformanceSummaryPieChart.destructor();
        }
        financialPerformanceSummaryPieChart = new dhtmlXChart({
            view: "pie3D",
            container: "financialPerformanceSummaryPieChart",
            value: "#total#",
            color: "#color#",
            label: "#activity#",
            pieInnerText: "#total#",
            shadow: 0
        });
        financialPerformanceSummaryPieChart.load(transaction_summary_datasetUrl, function () {

        });

        if (transactionsSummaryPieChart) {
            transactionsSummaryPieChart.destructor();
        }

        transactionsSummaryPieChart = new dhtmlXChart({
            view: "pie3D",
            container: "transactionsSummaryPieChart",
            value: "#transactions#",
            color: "#color#",
            tooltip: "#month#",
            label: "#month#",
            pieInnerText: "#transactions#",
            shadow: 0
        });
        transactionsSummaryPieChart.load(monthly_transaction_datasetUrl, function () {

        });

    }


    /*New Chart for receipt volume*/
    function loadFinancialActivityChart(id) {


        if (expenditureChart) {
            expenditureChart.destructor();
        }

        expenditureChart = new dhtmlXChart({
            view: "bar",
            width: 60,
            container: "input_purchases_chart_container",
            value: "#expenditure#",
            color: "#E74C3C",
            radius: 0,
            label: "#expenditure#",
            tooltip: "#expenditure#",
            item: {
                borderColor: "#ffffff",
                color: "#000000"
            },
            line: {
                color: "#ff9900",
                width: 10
            },
            xAxis: {
                title: "Retail Expenditure ",
                template: "#paymentMonth#",
                lines: true
            },

            yAxis: {
                start: 0,
                end: 5000,
                step: 1000,
                title: "&nbsp;&nbsp;Kwacha",
                lines: true
            }

        });
        var url = inputPurchasesDataUrl + "?farmerId=" + id;
        expenditureChart.load(url, "xml");
    }


    function loadAgricultureActivityChart(id) {

        if (incomeChart) {
            incomeChart.destructor();
            incomeChart = null;
        }


        incomeChart = new dhtmlXChart({
            view: "bar",
            width: 60,
            container: "commodity_sales_chart_container",
            value: "#sales#",
            color: "#2ECC71",
            radius: 0,
            label: "#sales#",
            tooltip: "Click to view further details",

            item: {
                borderColor: "#ffffff",
                color: "#000000"
            },
            line: {
                color: "#ff9900",
                width: 3
            },


            xAxis: {
                title: "Production Income",
                template: "#month#",
                lines: true

            },

            yAxis: {
                start: 0,
                end: 5000,
                step: 1000,
                title: "&nbsp;&nbsp;Kwacha",
                lines: true
            }


        });
        incomeChart.load(commoditySalesDataUrl + "?farmerId=" + id, "xml");
        incomeChart.attachEvent("onItemdblclick", displayProductionStatement);
    }

    function displayProductionStatement(){
        alert('displayProductionStatement');
    }

    function loadSchemeActivityChart(id) {

        if (schemeActivityChart) {
            schemeActivityChart.destructor();
        }


        schemeActivityChart = new dhtmlXChart({
            view: "bar",
            width: 60,
            container: "scheme_activity_chart_container",
            value: "#sales#",
            color: "#2ECC71",
            radius: 0,
            label: "#sales#",
            tooltip: "Click to view further details",

            item: {
                borderColor: "#ffffff",
                color: "#000000"
            },
            line: {
                color: "#ff9900",
                width: 3
            },


            xAxis: {
                title: "Crop Income",
                template: "#month#",
                lines: true

            },

            yAxis: {
                start: 0,
                end: 1000,
                step: 100,
                title: "&nbsp;&nbsp;Kwacha",
                lines: true
            }


        });
        schemeActivityChart.load(commoditySalesDataUrl + "?farmerId=" + id, "xml");
    }
</script>
</html>