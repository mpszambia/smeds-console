<%@ page import="com.mps.transfers.domain.business.ReportController" %>
<%@ page import="com.mps.transfers.domain.model.views.ReportGroup" %>
<%@ page import="java.util.ArrayList" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 23, 2010
  Time: 4:09:09 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<html>
<head><title>Simple jsp page</title></head>
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dataView/codebase/dhtmlxdataview.css"/>">
<script src="<c:url value="/dhtmlx/dataView/codebase/dhtmlxdataview.js"/>"></script>

<script>
    var reportArray;
    var view;

    function setupDataView() {
        reportArray = new Array();
        view = new dhtmlXDataView({
            container: "data_container",
            type: {
                template: "<div id='#ModuleName#' class='#css#' style='vertical-align:middle;' ><table valign='middle' style='font-family:Tahoma;font-size:8pt;font-weight:bold;width:100%'><tr><td>#ReportGroupName#</td></tr></table></div>",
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

        <%

            ReportController reportController = ReportController.getInstance();

              ArrayList<ReportGroup> allReportGroups = reportController.getReportGroups("");
              for(ReportGroup rptGrp:allReportGroups)
              {
                 pageContext.setAttribute("groupId",rptGrp.getGroupId());
                 pageContext.setAttribute("groupName",rptGrp.getGroupName());
                 pageContext.setAttribute("Description",rptGrp.getGroupDescription());
        %>
        addReportGroup("${groupName}", "${groupId}", "${Description}");
        <%
             }

        %>


        view.attachEvent("onItemClick", onItemClick);


    }

    function addReportGroup(groupName, groupId, description) {
        reportArray[groupName] = groupId;
        view.add({
            ReportGroupName: groupName,
            Description: description
        });
    }

    function onItemClick(itemId, ev, html) {

        var reportGroupName = view.get(itemId).ReportGroupName;
        var reportGroupId = reportArray[reportGroupName];

        parent.displayTransfer(reportGroupId);
    }
</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div id="data_container" style="width:100%;height:100%;height:100%;margin:0;padding:0"></div>

<script>
    setupDataView();
</script>
</body>

</html>