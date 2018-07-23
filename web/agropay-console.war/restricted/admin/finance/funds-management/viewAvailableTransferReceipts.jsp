<%@ page import="com.mps.transfers.domain.business.interfaces.ReceiptBookControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.views.TransferReceipt" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ page import="java.util.ArrayList" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Apr 27, 2012
  Time: 12:24:38 PM
  To change this template use File | Settings | File Templates.
--%>

<%
    ArrayList<TransferReceipt> transferReceipts = new ArrayList<TransferReceipt>();
    try {
        String bookSerialNumber = request.getParameter("bookSerialNumber");
        ReceiptBookControllerInterface receiptBookController = (ReceiptBookControllerInterface) SpringApplicationContext.getApplicationContext().getBean("receiptBookController");
        transferReceipts = receiptBookController.getTransferReceiptsByBook(bookSerialNumber);

    } catch (Exception ex) {
        ex.printStackTrace();
    }

    pageContext.setAttribute("transferReceipts", transferReceipts);
    pageContext.setAttribute("receiptCount", transferReceipts.size());


%>


<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>

<c:url var="iconBase" value="/images"/>

<html>
<head>
    <title>Receipt Book Status</title>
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
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Tabs.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolsGlobalInclude.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/BitmapButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/popcalendar.js"/>"></script>

    <style type="text/css">
        .specialBottomLine {
            border-bottom-color: #96c4ec;
            border-bottom-style: solid;
            border-bottom-width: 1px;
        }
    </style>

    <script language="javascript">
        var alertpath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnCancel', 0, "Close", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Close window');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnCancel') {
                //Parent is transferOut.jsp
                parent.closeWindow();
            }
        }
    </script>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:out value="${iconBase}"/>/body_fill.gif" leftmargin="0"
      topmargin="0" marginwidth="0" marginheight="0">
<%--Setup toolbar container--%>
<div id="toolBarObj"></div>
<%-- End toolbar container--%>
<div id="TabA" style="position: absolute; left: 0; top: 39px; width: 100%; visibility: visible;">
    <table width="100%" border="0" cellspacing="0" cellpadding="0">
        <tr>
            <td width="10">&nbsp;</td>
            <td>
                <table class="tabbox" width="100%" height="340" border="0" cellspacing="0" cellpadding="12"
                       align="center">
                    <tr>
                        <td valign="top">
                            <table width="100%" border="0" cellspacing="2" cellpadding="2" align="left">
                                <c:choose>
                                    <c:when test="${receiptCount == 0}">
                                        <tr>
                                            <td align="center" colspan="2">
                                                No unused receipts for this book.
                                            </td>
                                        </tr>
                                    </c:when>
                                    <c:otherwise>
                                        <tr>
                                            <td>Page Serial Number</td>
                                            <td>Transfer Number</td>
                                            <td>Transaction Type</td>
                                        </tr>
                                        <tr>
                                            <td colspan="3" height="3" align="center" class="specialBottomLine">
                                                &nbsp;
                                            </td>
                                        </tr>
                                        <c:forEach items="${transferReceipts}" var="transferReceipt">

                                            <tr>
                                                <td>&nbsp;&nbsp;<b><c:out
                                                        value="${transferReceipt.pageSerialNumber} "/></b>
                                                    <c:choose>
                                                    <c:when test="${transferReceipt.transferNumber != ''}">
                                                <td>${transferReceipt.transferNumber}</td>
                                                <td>${transferReceipt.transactionTypeValue}</td>
                                                </c:when>
                                                <c:otherwise>
                                                    <td>-</td>
                                                    <td>-</td>
                                                </c:otherwise>
                                                </c:choose>
                                            </tr>
                                            <tr>
                                                    <%--<td colspan = "2" height="3" align="center"><img style="position:relative; top:-5px;" src="<c:url value="/images/PrintPreviewBlock.gif"/>" width="100%" height="3"></td>--%>
                                                <td colspan="3" height="3" align="center" class="specialBottomLine">
                                                    &nbsp;
                                                </td>
                                            </tr>

                                        </c:forEach>
                                    </c:otherwise>
                                </c:choose>
                            </table>
                        </td>
                    </tr>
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
<%@ taglib prefix="html" uri="mps-html" %>
<html:blockContextMenu/></html>
<script>
    var toolbar = new dhtmlXToolbarObject("toolbarObj");

    setupToolBar(toolbar);
</script>