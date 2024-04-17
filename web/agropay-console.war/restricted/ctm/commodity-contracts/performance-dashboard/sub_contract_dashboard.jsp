
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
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

    String compoundValue = request.getParameter("contractId");
    String[] values = compoundValue.split("@");
    long contractId = -1L;
    if(values.length>1){
        contractId = Long.parseLong(values[1]);
    }

    Contract contract  = ConsoleApplicationCore.getInstance().getContractResource().getById(contractId).getPayload();
    pageContext.setAttribute("contract",contract);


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

<%--first row of charts here--%>
<div id="contract_performance_chart_container" style="width:90%;height:50%;background-color:#fff6ac;
border:1px solid #A4BED4;float:left;margin-right:10px;margin-left:10px;margin-bottom: 20px;"></div>
<script type="text/javascript">


    var dhxModuleLayout, dhxLayoutCenter;
    var dhtmlxWin;

    var searchProvince = 5;
    var searchLocation = 1;
    var searchProduct = 1;
    var distributionContractChart;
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
        loadDistributionContractChart();
    }

    function refreshCharts(){
        loadDistributionContractChart();

    }

    function loadDistributionContractChart(){
        if(distributionContractChart){
            distributionContractChart.destructor();
        }

        distributionContractChart =  new dhtmlXChart({
            view:"bar",
            width:60,
            container:"contract_performance_chart_container",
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
                title: "${contract.contractNumber} Snapshot",
                template: "#stockState#",
                lines: true
            },

            yAxis:{
                start:0,
                end:4000,
                step:500,
                title:"&nbsp;&nbsp;Tonnes",
                lines:true
            }
        });

        distributionContractChart.load("<c:url value="data/contract_performance_data.jsp?contractId=${param.contractId}" />","xml");
    }


</script>

</body>
</html>