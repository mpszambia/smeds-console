<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: May 15, 2012
  Time: 11:35:17 AM
  To change this template use File | Settings | File Templates.
--%>


<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<util:noCache/>


<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    boolean isAdmin = currentUser.isAdminUser();

    pageContext.setAttribute("currentUser", currentUser);
    pageContext.setAttribute("isAdmin", isAdmin);
%>


<c:url var="iconBase" value="/images"/>
<html>
<head><title>Receipt Book Status</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>BODY {
        border: 0;
        margin: 0;
        cursor: default;
    }</style>

    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>


    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Tabs.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolsGlobalInclude.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/BitmapButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/popcalendar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

    <style type="text/css">
        .specialBottomLine {
            border-bottom-color: #96c4ec;
            border-bottom-style: solid;
            border-bottom-width: 1px;
        }

        BODY {
            font-family: verdana;
            font-size: 12px;
        }

        .tableHeader {
            font-family: verdana;
            font-weight: bolder;
            vertical-align: top;

        }

        .tableFooter {
            font-family: verdana;
            font-weight: bolder;
            color: #666666;
        }

        .tableHeaderLabel {
            font-family: verdana;
            font-weight: bolder;
            font-size: medium;
        }

        .tableData {
            font-family: verdana;
            font-weight: normal;
            height: 10px;
        }
    </style>

    <script language="javascript">
        var alertpath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnCancel', 0, "Close", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Cancel search');

            /*toolbar.addSeparator("sep", 5);

             toolbar.addButton('btnRefresh', 6, "Refresh", "refresh.png", "refresh.png");
             toolbar.setItemToolTip('btnRefresh', 'Refresh window');

             */
            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnCancel') {
                //Parent is transferOut.jsp
                parent.closeWindow();
            } else if (buttonId == 'btnRefresh') {
                refresh();
            }
        }

        function refresh() {
            window.location.reload(true);
        }


        function revokeAssignment(bookSerialNumber) {
            var msg = 'Do you wish to claim book?';
            if (alertDlg(alertpath, 'dvuQuestion', msg, 400, 220, 'dvuYesNo', "", true) == 'yes') {

                var url = "<c:url value="actionRevokeReceiptBookAssignment.jsp"/>?bookSerialNumber=" + bookSerialNumber;
                var ajaxRequest = GetBrowserXMLHttpRequest();

                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState == 4) {

                        var response = ajaxRequest.responseText;

                        response = response.trim();

                        var responseColumns = response.split('|');
                        if (responseColumns != null && responseColumns.length > 1) {
                            var code = responseColumns[0];
                            var msg = responseColumns[1];

                            var msgBoard = document.getElementById('td_' + bookSerialNumber);

                            if (code == 1) {
                                msgBoard.style.color = 'green';
                                msgBoard.innerHTML = 'Reclaimed';
                            } else {
                                msgBoard.style.color = 'red';
                                msgBoard.innerHTML = msg;
                            }
                        }
                    }
                };
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }
        }

    </script>

</head>
<body>
<body bgcolor="#FFFFFF" text="#000000" background="<c:out value="${iconBase}"/>/body_fill.gif" leftmargin="0"
      topmargin="0" marginwidth="0" marginheight="0">
<sql:setDataSource dataSource="jdbc/ads"/>
<%--Setup toolbar container--%>
<div id="toolBarObj"></div>
<%-- End toolbar container--%>

<div id="TabA" style="position: absolute; left: 0; top: 39px; width: 100%; visibility: visible;">
    <table width="100%" border="0" cellspacing="0" cellpadding="0">
        <tr>
            <td width="10">&nbsp;</td>
            <td valign="top">
                <table class="tabbox" width="100%" border="0" cellspacing="1" cellpadding="0"
                       align="center">

                    <tr class="tableHeader">
                        <td>Book #</td>
                        <td>Start Page</td>
                        <td>End Page</td>
                        <td>Issued Receipts</td>
                        <td>Available Receipts</td>
                        <td>Status</td>
                        <td>Assignee</td>
                        <td>&nbsp;</td>
                    </tr>
                    <tr>
                        <td colspan="7" height="1" align="center" class="specialBottomLine">
                            &nbsp;
                        </td>
                    </tr>
                    <sql:query var="locationReceiptBooks">
                        SELECT b.serialNumber,b.startPage,b.endPage,
                        COUNT( NULLIF(tr.issued,0)) issued,
                        COUNT( NULLIF(tr.issued,1)) available,
                        b.open,ba.firstName,ba.lastName,ba.active
                        FROM receipt_books b
                        JOIN transfer_receipts tr ON ABS(tr.bookSerialNumber) = ABS(b.serialNumber)
                        LEFT JOIN
                        (SELECT agentId,bookSerialNumber,u.firstName,u.lastName,s.active FROM receipt_book_assignments s
                        JOIN users u ON s.agentId = u.userId
                        WHERE s.active = true AND u.latest = true) ba ON ABS(b.serialNumber) = ABS(ba.bookSerialNumber)

                        WHERE b.locationId = ? AND b.active = true
                        GROUP BY b.serialNumber
                        ORDER BY ABS(b.serialNumber) DESC;
                        <sql:param value="${param.locationId}"/>
                    </sql:query>

                    <c:forEach items="${locationReceiptBooks.rows}" var="receiptBook">
                        <tr>
                            <td>${receiptBook.serialNumber}</td>
                            <td>${receiptBook.startPage}</td>
                            <td>${receiptBook.endPage}</td>
                            <td>${receiptBook.issued}</td>
                            <td>${receiptBook.available}</td>
                            <td>${(receiptBook.open?'Open':'Closed')}</td>
                            <c:choose>
                                <c:when test="${receiptBook.active != null && receiptBook.active}">
                                    <td>${receiptBook.firstName} ${receiptBook.lastName}</td>
                                </c:when>
                                <c:otherwise>
                                    <td> &nbsp;&nbsp;&nbsp; -</td>
                                </c:otherwise>
                            </c:choose>
                            <c:choose>
                                <c:when test="${isAdmin}">
                                    <td id="td_${receiptBook.serialNumber}"><a style="cursor:hand;"
                                                                               title="Click here to claim the book"
                                                                               onclick="revokeAssignment('${receiptBook.serialNumber}');">Claim</a>
                                    </td>
                                </c:when>
                                <c:otherwise>
                                    <td>&nbsp;</td>
                                </c:otherwise>
                            </c:choose>


                        </tr>
                        <tr>
                            <td colspan="7" height="1" align="center" class="specialBottomLine">
                                &nbsp;
                            </td>
                        </tr>
                    </c:forEach>
                </table>
                <table class="tabshadow" width="100%" border="0" cellspacing="0" cellpadding="0" align="center">
                    <tr>
                        <td background="<c:out value="${iconBase}"/>/dg_bottom_shadow.gif" height="4"></td>
                    </tr>
                </table>
            </td>
            <td width="10">&nbsp;</td>
        </tr>
    </table>
</div>

</body>

<%--<html:blockContextMenu/></html>--%>
<script>
    var toolbar = new dhtmlXToolbarObject("toolbarObj");

    setupToolBar(toolbar);
</script>
</html>