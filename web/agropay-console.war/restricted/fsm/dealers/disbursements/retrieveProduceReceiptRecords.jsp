<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.BankConfirmationList" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 1, 2012
 Time: 10:18:07 AM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>


<%

    BankConfirmationList bankConfirmationList = new BankConfirmationList();
    String state = request.getParameter("state");
    boolean edit = false;
    try {

        if (state.equalsIgnoreCase("committed")) {
            edit = true;
            long bclId = Long.valueOf(request.getParameter("bclId"));
            RestResponse<BankConfirmationList> restResponse = ConsoleApplicationCore.getInstance().getBankConfirmationListResource().getById(bclId);
            if (restResponse.isSuccess()) {
                bankConfirmationList = restResponse.getPayload();
                pageContext.setAttribute("approved", bankConfirmationList.isApproved());
            }
        } else if (state.equalsIgnoreCase("free")) {
            long satelliteId = Long.valueOf(request.getParameter("satelliteId"));
            pageContext.setAttribute("satelliteId", satelliteId);
        }

    } catch (Exception ex) {
        ex.printStackTrace();
    }

    pageContext.setAttribute("bankConfirmationList", bankConfirmationList);
    pageContext.setAttribute("edit", edit);

%>

<html>
<head>
    <title>View Bank Confirmation ~ ${bankConfirmationList.bclCode}</title>
    <link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>

    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

    <script type="text/javascript">
        var dhxModuleLayout;
        var appSkin = 'dhx_skyblue';

        function setupLayout() {
            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C", appSkin);
            dhxModuleLayout.cells("a").hideHeader();
            setupModuleLayout();
        }

        function setupModuleLayout() {
            var gridUrl;
            if (${edit}) {
                gridUrl = "<c:url value="editBankConfirmationList.jsp"/>?bclId=${param.bclId}&requiresApproval=${!approved}";
                dhxModuleLayout.cells("a").attachURL(gridUrl);
            } else {
                gridUrl = "<c:url value="displayLocationPRCNs.jsp"/>?satelliteId=${param.satelliteId}";
                dhxModuleLayout.cells("a").attachURL(gridUrl);
            }
        }

        function loadNoContext() {
            parent.loadNoContext();
        }


        function refreshBCLGrid() {
            //parent is sub_invoices.jsp
            parent.refreshBCLGrid();
        }

        function progressOn() {
            //parent is sub_invoicing.jsp
            parent.moduleProgressOn();
        }

        function progressOff() {
            //parent is sub_invoicing.jsp
            parent.moduleProgressOff();
        }

    </script>

</head>
<body onload="setupLayout();">

</body>
</html>