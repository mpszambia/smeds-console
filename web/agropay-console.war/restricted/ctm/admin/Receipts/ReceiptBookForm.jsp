<%@ page import="com.mps.transfers.domain.business.interfaces.AddressControllerInterface" %>
<%@ page import="com.mps.transfers.domain.business.interfaces.ReceiptBookControllerInterface" %>
<%@ page import="com.mps.transfers.domain.business.interfaces.SecurityControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.views.ReceiptBook" %>
<%@ page import="com.mps.transfers.domain.model.views.ReceiptBookAssignment" %>
<%@ page import="com.mps.transfers.security.web.views.Location" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Apr 19, 2012
  Time: 1:56:11 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>

<%
    ReceiptBook receiptBook = null;
    long bookId = -1;
    boolean canEditBook = false;
    boolean isAssigned = true;
    boolean bookExists = false;
    String action = "";
    String agentName = "-";
    String locationName = "-";

    try {
        ReceiptBookControllerInterface receiptBookController = (ReceiptBookControllerInterface) SpringApplicationContext.getApplicationContext().getBean("receiptBookController");


        action = request.getParameter("action");

        if (action.equalsIgnoreCase("new")) {
            receiptBook = new ReceiptBook();
            canEditBook = true;
            isAssigned = false;
        } else {
            bookId = new Long(request.getParameter("bookId"));
            receiptBook = receiptBookController.getReceiptBookById(bookId);

            if (receiptBook.getLocationId() > 0) {
                AddressControllerInterface addressController = (AddressControllerInterface) SpringApplicationContext.getApplicationContext().getBean("addressController");
                Location location = addressController.getLocationById(receiptBook.getLocationId());

                if (location != null && location.getLocationId() > 0) {
                    locationName = location.getLocationName();
                }
            }

            bookExists = true;

            ReceiptBookAssignment receiptBookAssignment = receiptBookController.getActiveAssignmentByBookSerialNumber(receiptBook.getSerialNumber());
            if (receiptBookAssignment != null && receiptBookAssignment.getAssignmentId() > 0) {
                isAssigned = true;
                SecurityControllerInterface securityController = (SecurityControllerInterface) SpringApplicationContext.getApplicationContext().getBean("securityController");
                User agent = securityController.getUserById(receiptBookAssignment.getAgentId());

                if (agent != null && agent.getUserId() > 0) {
                    agentName = agent.getUserNames();
                }
            } else {
                isAssigned = false;
            }

            if (isAssigned) {
                canEditBook = false;
            } else {
                canEditBook = true;
            }
        }
    } catch (Exception ex) {
        ex.printStackTrace();
    }

    pageContext.setAttribute("receiptBook", receiptBook);
    pageContext.setAttribute("bookId", bookId);
    pageContext.setAttribute("canEditBook", canEditBook);
    pageContext.setAttribute("isAssigned", isAssigned);
    pageContext.setAttribute("bookExists", bookExists);
    pageContext.setAttribute("action", action);
    pageContext.setAttribute("agentName", agentName);
    pageContext.setAttribute("locationName", locationName);
%>

<html>
<head><title>Simple jsp page</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        BODY {
            border: 0;
            margin: 0;
            cursor: default;
        }
    </style>
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>

    <script language="javascript">
        var alertpath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';


        function showNoContext() {
            parent.loadNoContext();
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");

            toolbar.addButton('btnSave', 0, "Save", "document_ok.gif", "document_ok.gif");
            toolbar.setItemToolTip('btnSave', 'Save report group');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnClose', 2, "Close", "button_close.gif", "button_cancel.gif");
            toolbar.setItemToolTip('btnClose', 'Close');

            if (${!canEditBook}) {
                toolbar.disableItem('btnSave');
            }

            toolbar.attachEvent("onClick", onButtonClick);

        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnSave') {
                validateForm();
            }
            else if (buttonId == 'btnClose') {
                showNoContext();
            }
        }


        function validateForm() {
            var bgColor = "Yellow";

            var txtSerialNumber = document.getElementById('bookSerialNumber');
            var serialNumber = txtSerialNumber.value;

            txtSerialNumber.style.background = '';
            if (isEmpty(serialNumber) || unformatCurrency(serialNumber) <= 0) {
                txtSerialNumber.style.background = bgColor;

                var msg = "<br><font color='red'>Please enter the serial number</font><br>";
                alertDlg(alertpath, 'dvuExclamation', msg, 350, 160, 'dvuOKOnly');
            } else {

                var url = '<c:url value="ActionSerialNumberExists.jsp"/>?bookId=${bookId}&serialNumber=' + serialNumber;
                var messageBoard = document.getElementById('msgBoard');
                messageBoard.innerHTML = '';
                var ajaxRequest = GetBrowserXMLHttpRequest();
                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {

                    if (ajaxRequest.readyState == 4) {

                        var response = ajaxRequest.responseText;

                        response = response.trimAll();
                        var splitResult = response.split('|');

                        if (splitResult.length > 1) {
                            var code = splitResult[0];
                            var msg = splitResult[1];
                            if (code == 0) {
                                messageBoard.innerHTML = '';
                                processRegistration();
                            }
                            else {
                                if (code == 1) {
                                    txtSerialNumber.style.background = 'orange';
                                }
                                messageBoard.innerHTML = msg;
                            }
                        }
                        else {
                            messageBoard.innerHTML = "<font color='red'>System error. Contact the Administrator</font>";
                        }
                    }
                };
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }
        }

        function processRegistration() {

            var bgColor = "Yellow";

            var txtSerialNumber = document.getElementById('bookSerialNumber');
            var txtStartPage = document.getElementById('startPage');
            var txtEndPage = document.getElementById('endPage');

            var serialNumber = txtSerialNumber.value.trimAll();
            var startPage = txtStartPage.value.trimAll();
            var endPage = txtEndPage.value.trimAll();

            txtSerialNumber.style.background = '';
            txtStartPage.style.background = '';
            txtEndPage.style.background = '';

            if (isEmpty(serialNumber) || unformatCurrency(serialNumber) <= 0 || isEmpty(startPage) || unformatCurrency(startPage) <= 0 || isEmpty(endPage) || unformatCurrency(endPage) <= 0) {
                var msg = "Please provide the following:<br><font color='red'>";

                if (isEmpty(serialNumber) || unformatCurrency(serialNumber) <= 0) {
                    txtSerialNumber.style.background = bgColor;
                    msg += "<br>Book Serial Number";
                }
                if (isEmpty(startPage) || unformatCurrency(startPage) <= 0) {
                    txtStartPage.style.background = bgColor;
                    msg += "<br>Start Page";
                }
                if (isEmpty(endPage) || unformatCurrency(endPage) <= 0) {
                    txtEndPage.style.background = bgColor;
                    msg += "<br>End Page";
                }

                msg += "</font><br>";
                alertDlg(alertpath, 'dvuExclamation', msg, 350, 160, 'dvuOKOnly');

                return false;
            }
            else {
                /* var isActive = document.getElementById('bookIsActive').checked;
                 var bookIsOpen = document.getElementById('bookIsOpen').checked;*/
                var url;

                url = '<c:url value="ActionPersistReceiptBook.jsp"/>?action=${param.action}&bookId=${bookId}&serialNumber=' + serialNumber + "&startPage=" + startPage + "&endPage=" + endPage + "&isActive=true" + "&bookIsOpen=true";


                var ajaxRequest = GetBrowserXMLHttpRequest();
                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {

                    if (ajaxRequest.readyState == 4) {

                        var response = ajaxRequest.responseText;
                        response = response.trimAll();

                        var splitResult = response.split('|');
                        if (splitResult.length > 1) {
                            var code = splitResult[0];
                            var msg = splitResult[1];

                            var messageBoard = document.getElementById('msgBoard');
                            messageBoard.innerHTML = msg;

                            if (code == 0) {
                                toolbar.disableItem('btnSave');
                            }
                        }
                    }
                };
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }
        }

        function openBook() {

            var serialNumber = document.getElementById('bookSerialNumber').value;

            var url = '<c:url value="ActionOpenBook.jsp"/>?serialNumber=' + serialNumber;

            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {

                if (ajaxRequest.readyState == 4) {

                    var response = ajaxRequest.responseText;
                    response = response.trimAll();

                    var splitResult = response.split('|');
                    if (splitResult.length > 1) {
                        var code = splitResult[0];
                        var msg = splitResult[1];

                        if (code == 0) {
                            document.getElementById('openBook').style.display = 'none';
                            document.getElementById('closeBook').style.display = 'block';
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);

        }

        function closeBook() {
            var msg = "This action will close the book. Do you wish to proceed anyway?";
            if (${isAssigned}) {
                msg = "Book is assigned. Once closed the agent will not be able to use it. Do you wish to proceed anyway?";
            }
            if (alertDlg(alertpath, 'dvuQuestion', msg, 400, 220, 'dvuYesNo', "", true) == 'yes') {

                var serialNumber = document.getElementById('bookSerialNumber').value;

                var url = '<c:url value="ActionCloseBook.jsp"/>?serialNumber=' + serialNumber;

                var ajaxRequest = GetBrowserXMLHttpRequest();
                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {

                    if (ajaxRequest.readyState == 4) {

                        var response = ajaxRequest.responseText;
                        response = response.trimAll();

                        var splitResult = response.split('|');
                        if (splitResult.length > 1) {
                            var code = splitResult[0];
                            var msg = splitResult[1];


                            if (code == 0) {
                                document.getElementById('closeBook').style.display = 'none';
                                document.getElementById('openBook').style.display = 'block';
                            }
                        }
                    }
                };
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }
            else {
                return;
            }
        }

        function deactivateBook() {
            var msg = "This action will deactivate the book. Do you wish to proceed anyway?";
            if (${isAssigned}) {
                msg = "Book is assigned. Deactivating the book will also deactive the assignement. Do you wish to proceed anyway?";
            }
            if (alertDlg(alertpath, 'dvuQuestion', msg, 400, 220, 'dvuYesNo', "", true) == 'yes') {

                var serialNumber = document.getElementById('bookSerialNumber').value;

                var url = '<c:url value="ActionDeactivateBook.jsp"/>?serialNumber=' + serialNumber;

                var ajaxRequest = GetBrowserXMLHttpRequest();
                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {

                    if (ajaxRequest.readyState == 4) {

                        var response = ajaxRequest.responseText;
                        response = response.trimAll();

                        var splitResult = response.split('|');
                        if (splitResult.length > 1) {
                            var code = splitResult[0];
                            var msg = splitResult[1];

                            if (code == 0) {
                                document.getElementById('deactivateBook').style.display = 'none';
                                document.getElementById('activateBook').style.display = 'block';
                            }
                        }
                    }
                };
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }
            else {
                return;
            }
        }

        function activateBook() {

            var serialNumber = document.getElementById('bookSerialNumber').value;

            var url = '<c:url value="ActionActivateBook.jsp"/>?serialNumber=' + serialNumber;

            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {

                if (ajaxRequest.readyState == 4) {

                    var response = ajaxRequest.responseText;
                    response = response.trimAll();

                    var splitResult = response.split('|');
                    if (splitResult.length > 1) {
                        var code = splitResult[0];
                        var msg = splitResult[1];

                        if (code == 0) {
                            document.getElementById('activateBook').style.display = 'none';
                            document.getElementById('deactivateBook').style.display = 'block';
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);

        }

    </script>

</head>
<body bgcolor="#FFFFFF" text="#000000" leftmargin="0" topmargin="0" marginwidth="0"
      marginheight="0">
<%--<form action="" method="post" name="form1">--%>

<%--Setup toolbar container--%>
<div id="toolBarObj"></div>
<%-- End toolbar container--%>

<table class="controlbox" width="90%">
    <tr valign="top">
        <td>
            <FIELDSET>
                <LEGEND>Receipt Book Details :</LEGEND>

                <table width="100%">
                    <tr>
                        <td>
                            <%--Book details--%>
                            <c:choose>
                                <c:when test="${canEditBook}">
                                    <table class="fieldbox" width="70%" cellspacing="4" id="editableForm">

                                        <tr>
                                            <td>&nbsp;</td>
                                            <td><label id="msgBoard"></label></td>
                                        </tr>
                                        <c:if test="${bookExists}">
                                            <tr>
                                                <td width="32%" align="right">
                                                    <label for="locationName"><font size="1"
                                                                                    face="Tahoma"><b>Location:&nbsp;&nbsp;</b></font></label>
                                                </td>
                                                <td>
                                                    <input type="text" tabindex="1" class="textfield_effect_read_only"

                                                           id="locationName" name="locationName"
                                                           value="${locationName}" readonly>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td width="32%" align="right">
                                                    <label for="assignedTo"><font size="1" face="Tahoma"><b>Assigned
                                                        To:&nbsp;&nbsp;</b></font></label>
                                                </td>
                                                <td>
                                                    <input type="text" tabindex="1" class="textfield_effect_read_only"
                                                           id="assignedTo" name="assignedTo"
                                                           value="${agentName}" readonly>
                                                </td>
                                            </tr>
                                        </c:if>

                                        <tr>
                                            <td width="32%" align="right">
                                                <label for="bookSerialNumber"><font size="1" face="Tahoma"><b>Book
                                                    Serial
                                                    Number:&nbsp;&nbsp;</b><em><font
                                                        color="red">*</font></em></font></label>
                                            </td>
                                            <td width="68%" align="left">
                                                <input type="text" tabindex="0"
                                                       class="textfield_effect"
                                                       id="bookSerialNumber" name="bookSerialNumber"
                                                       value="${receiptBook.serialNumber}"
                                                       onkeypress="return ensureNumeric(this);"
                                                >
                                            </td>
                                        </tr>
                                        <tr>
                                            <td width="32%" align="right">
                                                <label for="startPage"><font size="1" face="Tahoma"><b>Start
                                                    Page:&nbsp;&nbsp;</b><em><font
                                                        color="red">*</font></em></font></label>
                                            </td>
                                            <td width="68%" align="left">
                                                <input type="text" tabindex="1"
                                                       class="textfield_effect"
                                                       id="startPage" name="startPage"
                                                       value="${receiptBook.startPage}"
                                                       onkeypress="return ensureNumeric(this);">
                                            </td>
                                        </tr>
                                        <tr>
                                            <td width="32%" align="right">
                                                <label for="endPage"><font size="1" face="Tahoma"><b>End
                                                    Page:&nbsp;&nbsp;</b><em><font
                                                        color="red">*</font></em></font></label>
                                            </td>
                                            <td width="68%" align="left">
                                                <input type="text" tabindex="2"
                                                       class="textfield_effect"
                                                       id="endPage" name="startPage"
                                                       value="${receiptBook.endPage}"
                                                       onkeypress="return ensureNumeric(this);">
                                            </td>
                                        </tr>
                                            <%--<tr>
                                                <td width="32%" align="right">
                                                    <label for="bookIsOpen"><font size="1"
                                                                                  face="Tahoma"><b>Open:&nbsp;&nbsp;</b><em><font
                                                            color="red">*</font></em></font></label>
                                                </td>
                                                <td>
                                                    <c:if test="${receiptBook.open}"><input type="checkbox" tabindex="3"
                                                                                            id="bookIsOpen"
                                                                                            name="bookIsOpen"
                                                                                            checked/>
                                                    </c:if>
                                                    <c:if test="${!receiptBook.open}"><input type="checkbox" tabindex="3"
                                                                                             id="bookIsOpen"
                                                                                             name="bookIsOpen"/>
                                                    </c:if>

                                                </td>
                                            </tr>--%>
                                    </table>
                                </c:when>
                                <c:otherwise>
                                    <table class="fieldbox" width="70%" cellspacing="4" id="unEditableForm">
                                        <tr>
                                            <td width="32%" align="right">
                                                <label for="locationName"><font size="1" face="Tahoma"><b>Location:&nbsp;&nbsp;</b></font></label>
                                            </td>
                                            <td>
                                                <input type="text" tabindex="1" class="textfield_effect_read_only"

                                                       id="locationName" name="locationName"
                                                       value="${locationName}" readonly>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td width="32%" align="right">
                                                <label for="assignedTo"><font size="1" face="Tahoma"><b>Assigned To:&nbsp;&nbsp;</b></font></label>
                                            </td>
                                            <td>
                                                <input type="text" tabindex="1" class="textfield_effect_read_only"

                                                       id="assignedTo" name="assignedTo"
                                                       value="${agentName}" readonly>
                                            </td>
                                                <%--<td colspan="2" align="center">
                                                    <c:choose>
                                                        <c:when test="${isAssigned}">
                                                            <label id="msgBoard"
                                                                   style="font-size:16;font-weight:bold;color:orange;display:block;">Book
                                                                is
                                                                assigned.</label>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <label id="msgBoard"></label>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>--%>
                                        </tr>
                                        <tr>
                                            <td width="32%" align="right">
                                                <label for="bookSerialNumber"><font size="1" face="Tahoma"><b>Serial
                                                    Number:&nbsp;&nbsp;</b><em><font
                                                        color="red">*</font></em></font></label>
                                            </td>
                                            <td width="68%" align="left">
                                                <input type="text" tabindex="0" class="textfield_effect_read_only"
                                                       id="bookSerialNumber" name="bookSerialNumber"
                                                       value="${receiptBook.serialNumber}" readonly
                                                       onkeypress="return ensureNumeric(this);"
                                                >
                                            </td>
                                        </tr>
                                        <tr>
                                            <td width="32%" align="right">
                                                <label for="startPage"><font size="1" face="Tahoma"><b>Start
                                                    Page:&nbsp;&nbsp;</b><em><font
                                                        color="red">*</font></em></font></label>
                                            </td>
                                            <td width="68%" align="left">
                                                <input type="text" tabindex="1" class="textfield_effect_read_only"
                                                       id="startPage" name="startPage"
                                                       value="${receiptBook.startPage}" readonly
                                                       onkeypress="return ensureNumeric(this);">
                                            </td>
                                        </tr>
                                        <tr>
                                            <td width="32%" align="right">
                                                <label for="endPage"><font size="1" face="Tahoma"><b>End
                                                    Page:&nbsp;&nbsp;</b><em><font
                                                        color="red">*</font></em></font></label>
                                            </td>
                                            <td width="68%" align="left">
                                                <input type="text" tabindex="2" class="textfield_effect_read_only"
                                                       id="endPage" name="startPage"
                                                       value="${receiptBook.endPage}" readonly
                                                       onkeypress="return ensureNumeric(this);">
                                            </td>
                                        </tr>

                                            <%--<tr>
                                                <td width="32%" align="right">
                                                    <label for="bookIsOpen"><font size="1"
                                                                                  face="Tahoma"><b>Open:&nbsp;&nbsp;</b><em><font
                                                            color="red">*</font></em></font></label>
                                                </td>
                                                <td>
                                                    <c:if test="${receiptBook.open}"><input type="checkbox" tabindex="3"
                                                                                            id="bookIsOpen"
                                                                                            name="bookIsOpen"
                                                                                            checked/>
                                                    </c:if>
                                                    <c:if test="${!receiptBook.open}"><input type="checkbox" tabindex="3"
                                                                                             id="bookIsOpen"
                                                                                             name="bookIsOpen"/>
                                                    </c:if>

                                                </td>
                                            </tr>--%>

                                            <%--<tr>
                                                <td width="32%" align="right">
                                                    <label for="bookIsActive"><font size="1"
                                                                                    face="Tahoma"><b>Active:&nbsp;&nbsp;</b><em><font
                                                            color="red">*</font></em></font></label>
                                                </td>
                                                <td>
                                                    <c:if test="${receiptBook.active}"><input type="checkbox" tabindex="3"
                                                                                              id="bookIsActive"
                                                                                              name="bookIsActive"
                                                        &lt;%&ndash;disabled="true"&ndash;%&gt;
                                                                                              checked/>
                                                    </c:if>
                                                    <c:if test="${!receiptBook.active}"><input type="checkbox" tabindex="3"
                                                                                               id="bookIsActive"
                                                        &lt;%&ndash;disabled="true"&ndash;%&gt;
                                                                                               name="bookIsActive"/>
                                                    </c:if>

                                                </td>
                                            </tr>--%>
                                    </table>


                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td valign="top" align="left">
                            <%--Administrative Tasks--%>
                            <c:if test="${bookExists}">
                                <fieldset
                                        style="vertical-align:top;width:auto;height:auto;margin-left:8pt;display:block;">
                                    <legend><label>Administrative Tasks</label></legend>
                                    <table>
                                        <tr>
                                            <c:choose>
                                                <c:when test="${receiptBook.open}">
                                                    <td id="closeBook" style="display:block;"><a onclick="closeBook();"
                                                                                                 style="cursor:hand;"
                                                                                                 title="Click here to close the book">Close
                                                        book</a></td>
                                                    <td id="openBook" style="display:none;"><a onclick="openBook();"
                                                                                               style="cursor:hand;"
                                                                                               title="Click here to open the book">Open
                                                        book</a></td>
                                                </c:when>
                                                <c:otherwise>
                                                    <td id="openBook" style="display:block;"><a onclick="openBook();"
                                                                                                style="cursor:hand;"
                                                                                                title="Click here to open the book">Open
                                                        book</a></td>
                                                    <td id="closeBook" style="display:none;"><a onclick="closeBook();"
                                                                                                style="cursor:hand;"
                                                                                                title="Click here to close the book">Close
                                                        book</a></td>
                                                </c:otherwise>
                                            </c:choose>
                                        </tr>
                                        <tr>
                                            <c:choose>
                                                <c:when test="${receiptBook.active}">
                                                    <td id="deactivateBook" style="display:block;"><a
                                                            onclick="deactivateBook();"
                                                            style="cursor:hand;"
                                                            title="Click here to deactivate the book">Deactivate
                                                        book</a></td>
                                                    <td id="activateBook" style="display:none;"><a
                                                            onclick="activateBook();"
                                                            style="cursor:hand;"
                                                            title="Click here to activate the book">Activate
                                                        book</a></td>
                                                </c:when>
                                                <c:otherwise>
                                                    <td id="activateBook" style="display:block;"><a
                                                            onclick="activateBook();"
                                                            style="cursor:hand;"
                                                            title="Click here to activate the book">Activate
                                                        book</a></td>
                                                    <td id="deactivateBook" style="display:none;"><a
                                                            onclick="deactivateBook();"
                                                            style="cursor:hand;"
                                                            title="Click here to deactivate the book">Deactivate
                                                        book</a></td>
                                                </c:otherwise>
                                            </c:choose>
                                        </tr>

                                    </table>
                                </fieldset>
                            </c:if>
                        </td>
                    </tr>
                </table>

            </FIELDSET>
        </td>
    </tr>
</table>

<script>

    var toolbar = new dhtmlXToolbarObject("toolbarObj");

    setupToolBar(toolbar);

</script>
</body>
</html>