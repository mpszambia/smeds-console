<%--
  Mobile Payment Solutions.
  Author: Emmanuel
  Date: Feb 17, 2020
  Time: 4:44:35 PM
  Purpose:Asset Dashboard
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix = "fmt" uri = "http://java.sun.com/jsp/jstl/fmt" %>

<html>
<head>
    <meta http-equiv="cache-control" content="no-store" />
    <meta http-equiv="expires" content="Tue, 01 Jan 1980 1:00:00 GMT" />
    <meta http-equiv="pragma" content="no-cache" />
</head>

<script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>

<script src="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.js" />"></script>
<link rel="STYLESHEET" type="text/css" href="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.css"/>"/>
<script src="<c:url value="/javascript/scripts.js" />"></script>
<link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">


<style>
    .dhx_chart_title{
        padding-left:3px
    }


    #toolBarObj{
        width: 97%;
        display: inline-block;
        text-align: right;
    }
</style>

<body onload="loadCharts();" style="background-color:${pageColor};">
<sql:setDataSource dataSource="jdbc/ads"/>
<div  style="display: block; width:30%;height:100%;background-color:#ffffff;
border:1px solid #A4BED4;float:left;margin-right:10px;margin-left:10px;margin-bottom: 20px;">
    <form action="#" method="post" id="form1" name="form1">
        <%--Setup toolbar container--%>
        <div id="toolBarObj"></div>
        <%-- End toolbar container--%>
            <table>
                        <tr>
                            <td>
                                <table  border="0" cellspacing="0" cellpadding="1">
                                    <sql:query var="attributeData" >
                                        SELECT DISTINCT CONCAT(u.firstName,' ',u.lastName) AS inspector , pa.assetReference ,pfa.creationTime
                                        FROM production_asset_attributes pfa
                                        LEFT JOIN production_assets pa ON  pa.assetId = pfa.assetId
                                        LEFT JOIN users u ON  u.userId = pfa.createdBy
                                        WHERE pfa.assetId = ?
                                        <sql:param value="${param.assetId}" />
                                    </sql:query>
                                    <c:forEach items="${attributeData.rows}" var="attributeDatas">
                                        <tr>

                                            <td>
                                        <tr>
                                            <td>
                                                <div id="toolBarObj"></div>
                                                <b> Asset Reference : </b>
                                                <c:out value="${attributeDatas.assetReference}"/>

                                            </td>

                                        </tr>
                                        </td>
                                        <td>
                                            <tr>
                                                <td>
                                                    <b> Inspector : </b>
                                                    <c:out value="${attributeDatas.inspector}"/>
                                                </td>
                                            </tr>
                                        </td>
                                        <td>
                                            <tr>
                                                <td>
                                                    <b> Creation Time : </b>
                                                    <fmt:formatDate type = "both" value = "${attributeDatas.creationTime}" />
                                                </td>
                                            </tr>
                                        </td>
                                        </tr>
                                    </c:forEach>
                                </table>
                                <hr>

                            </td>
                        </tr>
                        <tr>

                            <td>
                                <table  border="0" cellspacing="0" cellpadding="1">
                                    <tr>
                                        <td><b>Attribute Name</b></td>
                                        <td><b>Attribute Value</b></td>
                                    </tr>
                                    <sql:query var="assetAttributeData">
                                        SELECT concat(u.firstName,' ',u.lastName) as inspector, pa.assetReference, pfa.attributeId, pfa.assetId,pfa.attributeName, pfa.attributeValue,pfa.creationTime,pfa.createdBy
                                        FROM production_asset_attributes pfa
                                        LEFT JOIN production_assets pa ON  pa.assetId = pfa.assetId
                                        LEFT JOIN users u ON  u.userId = pfa.createdBy
                                        WHERE pfa.assetId = ?
                                        <sql:param value="${param.assetId}" />
                                    </sql:query>
                                    <c:forEach items="${assetAttributeData.rows}" var="assetAttributeDatas">
                                        <tr>

                                            <td>
                                                <table >
                                                    <tr>
                                                        <td><c:out value="${assetAttributeDatas.attributeName}"/></td>
                                                    </tr>
                                                </table>
                                            </td>
                                            <td>
                                                <table >
                                                    <tr>
                                                        <td><c:out value="${assetAttributeDatas.attributeValue}"/></td>
                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </table>
                            </td>
                        </tr>
                    </table>
    </form>
    </div>
<%--adjacent--%>
<div id="yeild_volume_chart_container" style=" display: block; width:67%;height:100%;background-color:#ffffff;
border:1px solid #A4BED4;float:right;margin-bottom: 20px;"></div>
<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhtmlxWin;
    var  yeildVolumeChart;

    /**
     *
     */
    function loadCharts(){
        loadAssetYeildDataUrlChart();
    }

    function loadAssetYeildDataUrlChart(){
        var yeildDataUrl = '<c:url value="../data/asset_yeild_volume_data.jsp"/>?assetId='+${param.assetId};
        var yeildVolumeChart =  new dhtmlXChart({
            view:"line",
            container:"yeild_volume_chart_container",
            value:"#volume#",
            label:"#volume#",
            tooltip: "#week#",
            item:{
                borderColor:"#ffffff",
                color:"#5CE53D"
            },
            line:{
                color:"#ff9900",
                width:3
            },
            xAxis:{
                title:"Weeks",
                template:"#week#"
            },
            yAxis:{
                title:"Liters per week"
            },
        });

        yeildVolumeChart.load(yeildDataUrl,"json");
    }




    function setupToolBar(toolbar)
    {
        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnPtn', 0, "print", "print.gif", "print.gif");
        toolbar.setItemToolTip('btnPtn', 'Print Report');
        toolbar.addSeparator("sep", 1);
        toolbar.attachEvent("onClick", onButtonClick);
        return true;
    }


    function onButtonClick(buttonId)
    {
        if (buttonId === 'btnPtn') {
           // alert("printing");
            ProcessForm();
        }

    }


    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);






</script>

</body>
</html>