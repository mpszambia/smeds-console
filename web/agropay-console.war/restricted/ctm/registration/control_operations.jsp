<%@ page import="com.mps.transfers.security.web.views.User" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: May 16, 2012
  Time: 10:48:11 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%
    User currentUser = new User();
    String transferId = "";
    try {
        currentUser = (User) session.getAttribute(User.SessionAttributeName);
        transferId = request.getParameter("transferId");
    } catch (Exception ex) {
        ex.printStackTrace();
    }

    pageContext.setAttribute("transferId", transferId);
    pageContext.setAttribute("currentUser", currentUser);
%>
<html>
<head><title>Lifecycle Operations</title>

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

        var dhxModuleLayout, dhxTransferDetailsLayout, dhxTransferManagementLayout;
        var dhxTabbar;
        var appSkin = 'dhx_skyblue';

        function setupLayout() {
            dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
            dhxModuleLayout.cells("a").hideHeader();

            dhxTabbar = dhxModuleLayout.cells("a").attachTabbar();
            dhxTabbar.addTab("tab1", "Details", "100px");
            dhxTabbar.addTab("tab2", "Manage", "100px");
            dhxTabbar.setImagePath("<c:url value="/dhtmlx/dhtmlxTabbar/codebase/imgs"/>");

            /**
             * Setting out the transfer details tab
             */
            dhxTransferDetailsLayout = dhxTabbar.cells("tab1").attachLayout("1C");
            setUpTransferDetailsLayout(dhxTransferDetailsLayout);


            /**
             * Setting out transfer management tab
             */
            dhxTransferManagementLayout = dhxTabbar.cells("tab2").attachLayout("1C");
            setUpTransferManagementLayout(dhxTransferManagementLayout);

            dhxTabbar.setTabActive('tab2');
            dhxTabbar.setTabActive('tab1');
        }

        function setUpTransferDetailsLayout(layout) {

            layout.cells("a").hideHeader();
            layout.cells("a").attachURL("<c:url value="../transfers/viewStaticTransferSummary.jsp"/>?transferId=${param.transferId}");

        }

        function setUpTransferManagementLayout(layout) {

            layout.cells("a").hideHeader();
            layout.cells("a").attachURL("<c:url value="../transfers/manageTransfer.jsp"/>?transferId=${param.transferId}");

        }

        function reloadTransferGrid(params) {

            //parent is sub_loading_operations.jsp
            parent.reloadTransferGrid(params);

        }

    </script>

</head>
<body onload="setupLayout();" style="margin:0;padding:0">

</body>
</html>