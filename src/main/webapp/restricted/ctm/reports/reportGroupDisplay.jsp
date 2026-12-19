<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 23, 2010
  Time: 4:44:18 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head><title>Simple jsp page</title></head>

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dataView/codebase/dhtmlxdataview.css"/>">
<script src="<c:url value="/dhtmlx/dataView/codebase/dhtmlxdataview.js"/>"></script>

<script>

    var reportGroupArray;
    var view;

    function setupDataView() {
        reportGroupArray = new Array();
        view = new dhtmlXDataView({
            container: "data_container",
            type: {
                template: "<div id='#ModuleName#' class='#css#' style='vertical-align:middle;' ><table valign='middle' style='font-family:Tahoma;font-size:8pt;font-weight:bold;width:100%'><tr><td> &nbsp; #ReportGroupName#</td></tr></table></div>",
                margin: 0,
                padding: 0,
                height: 25,
                width: '*'
            },
            tooltip: {
                template: "#Description#"
            },
            //            pager: {
            //                container: "paging_here",
            //                size: 7
            //            },
            drag: true
        });

        addReportGroup("Detailed LFR Reports", "RG1", "Shows the total LFR details of each given plant by day");
        /*addReportGroup("Truck Reports", "RG2", "Shows various report on trucks");*/
        /* addReportGroup("Prioritization Reports", "RG3", "Shows various report on trucks");*/
        addReportGroup("Order Fulfillment Reports", "RG4", "Shows performance on loads");
        view.attachEvent("onItemClick", onItemClick);
    }

    function addReportGroup(reportGroupName, reportGroupId, description) {
        reportGroupArray[reportGroupName] = reportGroupId;
        view.add({
            ReportGroupName: reportGroupName,
            Description: description
        });
    }

    function onItemClick(itemId, ev, html) {

        var reportGroupName = view.get(itemId).ReportGroupName;
        var reportGroupId = reportGroupArray[reportGroupName];
        parent.showReportSelector(reportGroupId, reportGroupName);
    }
</script>
<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div id="data_container" style="position:absolute;top:0px;left:0px;width:100%;height:100%;margin:0;padding:0"></div>

<script>
    setupDataView();
</script>
</body>
</html>