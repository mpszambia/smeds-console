<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 17, 2010
  Time: 11:54:44 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<html>
<head><title>Simple jsp page</title>

</head>

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript">
    var dhxModuleLayout, dhxLayoutCenter;

    function setupLayout() {
        setupInnerLayout();
    }

    function loadNoContext(contextUrl) {
        dhxLayoutCenter.cells("b").attachURL(contextUrl);
    }

    function setupInnerLayout() {
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxModuleLayout.cells("a").hideHeader();
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("2U");

        dhxLayoutCenter.cells("a").hideHeader();
        dhxLayoutCenter.cells("b").hideHeader();
        dhxLayoutCenter.cells("a").setWidth(265)

        var contextUrl = "NoContext.jsp";
        loadNoContext(contextUrl);

        setupReportGroups();

    }

    function setupReportGroups() {
        dhxLayoutCenter.cells("a").setText("Report Groups");
        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").attachURL("<c:url value="/restricted/ctm/reports/reportGroupDisplay.jsp"/> ");
    }

    function showReportSelector(groupId, groupName) {
        dhxLayoutCenter.cells("b").attachURL("<c:url value="/restricted/reports/ReportPanel.jsp"/>?groupName=" + groupName + "&groupId=" + groupId + "&dynamic=false");
    }


    function moduleProgressOn() {
        if (parent && typeof parent.applicationProgressOn === 'function') {
            parent.applicationProgressOn();
        }
    }

    function moduleProgressOff() {
        if (parent && typeof parent.applicationProgressOff === 'function') {
            parent.applicationProgressOff();
        }
    }



</script>


<body onload="setupLayout();">

</body>

</html>