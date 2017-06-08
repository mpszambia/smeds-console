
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
    <meta http-equiv="cache-control" content="no-store" />
    <meta http-equiv="expires" content="Tue, 01 Jan 1980 1:00:00 GMT" />
    <meta http-equiv="pragma" content="no-cache" />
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
    pageContext.setAttribute("month",month);
    String pageColor = "#e6f5fb";
    pageContext.setAttribute("pageColor",pageColor);


%>
<style>
    .dhx_chart_title{
        padding-left:3px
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
         height="24" >
</div>

<%--below--%>
<div id="commodity_sales_chart_container" style="display: block; width:97%;height:45%;background-color:#ffdde1;
border:1px solid #A4BED4;float:left;margin-left:10px;margin-bottom: 20px;"></div>
 <%--adjacent--%>
<div id="input_purchases_chart_container" style=" display: block; width:97%;height:45%;background-color:#c3ff90;
border:1px solid #A4BED4;float:left;margin-left:10px;margin-bottom: 20px;"></div>
<script type="text/javascript">


    var dhxModuleLayout, dhxLayoutCenter;
    var dhtmlxWin;

    var commoditySalesDataUrl = '<c:url value="data/farmer_commodity_sales_data.jsp"/>';
    var inputPurchasesDataUrl = '<c:url value="data/farmer_input_purchases_data.jsp"/>';

    var searchProvince = 5;
    var searchLocation = 1;
    var searchProduct = 1;

    var volumeChart, completedPercentageChart,fulfilledChart,overSpillChart,regDisChart,cicoChart,wiwoChart;
    var inputPurchasesChart, nationalVolumeChart, yearVolumeChart, commoditySalesChart;
    var dhxToolbar, dhxFilterToolbar;
    var month = "${month}";

    function changeBackColor(element,state){
        if(state){
            element.style.backgroundColor = '#fff2a6';
        }else{
            element.style.backgroundColor = '${pageColor}';

        }
    }

    /**
     *
     */
    function loadCharts(){
        try {
            loadCommoditySalesChart('${param.farmerId}');
            loadInputPurchasesChart('${param.farmerId}');
        }catch(err) {
           alert(err.message);
        }
    }

    function refreshCharts(){
        loadCommoditySalesChart();
        loadInputPurchasesChart();

    }

    /*New Chart for receipt volume*/
    function loadInputPurchasesChart(id){

        if(inputPurchasesChart){
            inputPurchasesChart.destructor();
        }

        inputPurchasesChart =  new dhtmlXChart({
            view:"bar",
            width:60,
            container:"input_purchases_chart_container",
            value:"#totalVolume#",
            color:"#336E3D",
            radius:0,
            label:"#totalVolume#",
            tooltip: "#totalVolume#",
            item:{
                borderColor:"#ffffff",
                color:"#000000"
            },
            line:{
                color:"#ff9900",
                width:10
            },
            xAxis:{
                title: "Purchases ",
                template: "#stockState#",
                lines: true
            },

            yAxis:{
                start:0,
                end:1000,
                step:100,
                title:"&nbsp;&nbsp;Tonnes",
                lines:true
            }

        });
        inputPurchasesChart.load(inputPurchasesDataUrl + "?farmerId=" + id,"xml");
    }


    function loadCommoditySalesChart(id){
        if(commoditySalesChart){
            commoditySalesChart.destructor();
        }

        if(inputPurchasesChart){
            inputPurchasesChart.destructor();
            inputPurchasesChart = null;
        }


        commoditySalesChart =  new dhtmlXChart({
            view:"bar",
            width:60,
            container:"commodity_sales_chart_container",
            value:"#volume#",
            color:"#69C47A",
            radius:0,
            label:"#volume#",
            tooltip: "Click to view further details",

            item:{
                borderColor:"#ffffff",
                color:"#000000"
            },
            line:{
                color:"#ff9900",
                width:3
            },


            xAxis:{
                title: "Sales" ,
                template: "#locationCode#",
                lines: true

            },

            yAxis:{
                start:0,
                end:1000,
                step:100,
                title:"&nbsp;&nbsp;Tonnes",
                lines:true
            }


        });

        commoditySalesChart.load(commoditySalesDataUrl + "?farmerId=" + id,"xml");
    }
</script>

</body>
</html>