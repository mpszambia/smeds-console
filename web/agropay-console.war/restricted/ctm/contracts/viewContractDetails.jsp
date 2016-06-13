<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.LoadFulfillmentRecord" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions"
           prefix="fn" %>

<html>
<head>
    <title>RDA</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style type="text/css">
        BODY {
            border: 0;
            margin: 0;
            cursor: default;
        <c:if test="${transferExpired}"> background-color: #ece8e8;
        </c:if>
        }
    </style>

    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase"/>"></script>

    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/WindowTracking.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/XmlParser.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/util.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/gen_Validatorv31.js" />"></script>
    <script type="text/javascript" language="JavaScript">

        var receiveLimitNotExceeded = false;
        var launchWinDhxWins, launchWinDhtmlxWin;
        var myparent;


        function loadDisbursementTransferGrid(tranxNumber) {
            parent.loadDisbursementTransferGrid(tranxNumber);
        }

        function loadParentContext(contextUrl) {
            parent.loadContext(contextUrl);

        }

        function makeServerCall(url) {
            var isProceed = false;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {

                if (ajaxRequest.readyState == 4) {
                    isProceed = true;
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);

            return isProceed;
        }

        /**
         * Parent is sub_disburse.jsp
         */
        function refreshParentGrid(tranxNumber, searchField, searchMode) {

            if (searchMode != null) {
                searchMode = "";
                searchField = (searchField == null) ? "" : searchField;

                parent.refreshGrid(searchField, searchMode);
            }
            else {
                parent.refreshGrid(tranxNumber);
            }
        }

        function launchDHXWin(w, h, srcURL, resizable, title) {

            launchWinDhxWins = new dhtmlXWindows();
            launchWinDhtmlxWin = launchWinDhxWins.createWindow("launchWinDialog", 0, 0, w, h);

            launchWinDhtmlxWin.attachURL(srcURL);
            launchWinDhtmlxWin.setText(title);
            launchWinDhtmlxWin.button("park").hide();

            if (resizable)
                launchWinDhtmlxWin.allowResize();
            else
                launchWinDhtmlxWin.denyResize();
        }

        function closeWindow() {
            launchWinDhtmlxWin.close();
        }


        /**
         * Initiates the sending of a transfer from the source branch
         * to the destination branch
         */
        function dispatchTransfer() {

            var btn = document.getElementById("btnDispatch");
            toolbar.disableItem('btnDispatch');

            if (document.viewOFRForm.onsubmit()) {
                document.viewOFRForm.submit();

                dispatchTransfer = blockIt();
                return false;
            } else {
                toolbar.enableItem('btnDispatch');
                return false;
            }
        }

        /**
         * Initiates the submission of a transfer from the consultant
         * to the branch manager
         */
        function submitTransferForApproval() {
            toolbar.disableItem('btnSubmit');
            if (document.viewOFRForm.onsubmit()) {
                document.viewOFRForm.submit();

                submitTransferForApproval = blockIt();
                return false;

            } else {
                toolbar.enableItem('btnSubmit');
                return false;
            }
        }

        /**
         * We make the form editable at this point, using the new transfer form as the platform
         */
        function editOFR() {
            var transferId = document.getElementById("transferId").value;
            var url = "";
            <%--var url = '<c:url value="/restricted/modules/transfers/new/newTransfer.jsp"/>?state=';--%>
            window.location.replace(url);
            editOFR = blockIt();
            return false;
        }


    </script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/css/style.css"/>"/>
    <script type="text/javascript">


        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");

            /*toolbar.addButton('btnEdit', 2, "Edit", "edit.gif", "edit.gif");
             toolbar.setItemToolTip('btnEdit', 'Edit Transfer');
             toolbar.addSeparator("sep3", 3);*/

            toolbar.addButton('btnPrint', 4, "Print", "printer.png", "printer.png");
            toolbar.setItemToolTip('btnPrint', 'Print Transfer');
            toolbar.addSeparator("sep5", 5);

            /*   toolbar.addButton('btnCancel', 6, "Delete", "garbage.png", "garbage.png");
             toolbar.setItemToolTip('btnCancel', 'Delete Transfer');
             toolbar.addSeparator("sep7", 7);*/

            toolbar.addButton('btnClose', 6, "Close", "button_close.gif", "button_cancel.gif");
            toolbar.setItemToolTip('btnClose', 'Close');
            toolbar.attachEvent("onClick", onButtonClick);
        }

        function returnAxleConfiguration(configuration, scaleId) {
            var required;
            required = configuration;

            return required;
        }

        function onButtonClick(buttonId) {
            switch (buttonId) {
                case "btnSubmit":
                {
                    submitTransferForApproval();
                }
                    break;
                case "btnEdit":
                {
                    editOFR();
                }
                    break;
                case "btnDispatch":
                {
                    dispatchTransfer();
                }
                    break;

                case "btnClose":
                {
                    parent.loadModuleContext();
                }
                    break;
            }
        }

        function onChange() {
            var consultantId = document.viewOFRForm.activeConsultants.value;
            var disbursementLocationId = document.viewOFRForm.disbursementLocationId.value;
            document.viewOFRForm.consultantId.value = consultantId;
        }

    </script>
    <%
        String lfrId = request.getParameter("lfrId");
        LoadFulfillmentRecord lfr = ConsoleApplicationCore.getInstance().getLoadFulfillmentRecordResource().getLoadFulfillment(lfrId).getPayload();

        PriorityTable priorityTable = null;
        RestResponse<PriorityTable> restResponse = ConsoleApplicationCore.getInstance().getPriorityTableResource().getPriorityTableByOfrId(Long.valueOf(lfrId));
        if (restResponse.isSuccess()) {
            priorityTable = restResponse.getPayload();
        }

        pageContext.setAttribute("lfr", lfr);
        pageContext.setAttribute("lfrStatus", lfr.getLfrStatus());
        pageContext.setAttribute("isQueued", restResponse.isSuccess());
        pageContext.setAttribute("priorityTable", priorityTable);
    %>

    <style type="text/css">
        BODY {
            border: 0;
            margin: 0;
            cursor: default;
        }

        .cashClassification {
            font-family: Tahoma;
            font-weight: bold;
        }

        .valueField {
            font-family: Tahoma;
            font-weight: normal;
        }

        .cashClassification_consolidation {
            font-family: Tahoma;
            font-weight: bold;
            color: #009999;
        }

        .cashClassification_summary {
            font-family: Tahoma;
            font-weight: bold;
            color: #006666;
        }

        .header {
            font-family: Tahoma;
            font-weight: bolder;
        }

        .actual {
            font-family: Tahoma;
            font-weight: bold;
        }

        DIV {
            font-family: Tahoma;
            font-weight: bold;
        }

        .warning {
            /*visibility:hidden;*/
            display: none;
            font-family: Tahoma;
            font-weight: bold; /*color:red;           */
        }

        HR {
            width: 100%; /*font-size:smaller;*/
            color: green;
            vertical-align: bottom;
        }

        .specialTD {
            border-bottom-color: green;
            border-bottom-style: dashed;
            border-bottom-width: 1px;

        }
    </style>
</head>
<body>
<div id="divControlForm" style="position:absolute; width:100%; height:100%; overflow:auto; visibility:visible;">
    <form action="#" name="viewOFRForm" id="viewOFRForm" class="mpsform">
        <c:set var="iFrameSrc" value="/html/blank.html"/>
        <c:set var="dateFormat" value="dd MMM yyyy HH:mm"/>
        <iframe name="codeframe" src="<c:url value="${iFrameSrc}" />"
                style="position: absolute; top: 0px; left: 0px; width: 0; height: 0; display:none"></iframe>
        <%--place toolbar here--%>
        <div id="toolBarObj"></div>
        <%--end toolbar--%>
        <%--start form here--%>
        <table id="controlDetailsTable" style="width: 100%;">
            <tr>
                <td valign="top">
                    <fieldset style="width:90%;margin-left:8pt;">
                        <legend>LFR Details</legend>
                        <hr width="100%" size="1" style="color:green;" align="center">
                        <table>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>LFR Number</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${lfr.lfrNumber}</font></label>

                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Vehicle Registration</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${lfr.vehicle.licensePlateNumber}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Customer</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1"
                                                 face="Tahoma">${lfr.load.customer.customerName}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Load #</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${lfr.load.orderNumber}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Status</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${lfr.lfrStatus.value}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Date of Registration</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma"><fmt:formatDate
                                            value="${lfr.creationTime}"
                                            pattern="${dateFormat}"/></font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Contact Person</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${lfr.vehicle.contactPerson}</font></label>
                                </td>
                            </tr>
                        </table>
                    </fieldset>
                </td>
                <td valign="top">
                    <fieldset style="width:90%;margin-left:8pt;">
                        <legend>LFR Priority Values</legend>
                        <hr width="100%" size="1" style="color:green;" align="center">
                        <table>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>LFR Number</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${lfr.lfrNumber}</font></label>

                                </td>
                            </tr>
                            <tr>
                                <td colspan="2">
                                    <hr width="100%" size="1" style="color:green;" align="center">
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Client Priority Score</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${priorityTable.clientPriority}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Region Of Delivery Score</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${priorityTable.regionOfDeliveryPriority}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Delivery Type Score</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1"
                                                 face="Tahoma">${priorityTable.deliveryTypePriority}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Load Volume</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${priorityTable.orderVolume}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Check-In Time</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${priorityTable.checkInTime}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td colspan="2">
                                    <hr width="100%" size="1" style="color:green;" align="center">
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Total Priority Score</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${priorityTable.priorityScore}</font></label>
                                </td>
                            </tr>
                        </table>
                    </fieldset>
                </td>
            </tr>
        </table>
    </form>
</div>
</body>
<script type="text/javascript">
    var toolbar = new dhtmlXToolbarObject("toolbarObj");
    setupToolBar(toolbar);

    function displayTicket(ticket) {

        var ticketTable = document.getElementById("ticketTable");
        var tktNumber = document.getElementById("tktNumber");
        tktNumber.innerHTML = ticket;
        //retrieveTicketDetails(ticket);
        ticketTable.style.visibility = "visible";
        parent.hideControlsGrid(200);

    }

    function displayControlViolations(controlNumber) {
        alert('displaying violations for ' + controlNumber);
        var controlViolationsGrid = document.getElementById("controlViolationsGrid");
        var cntrlNumber = document.getElementById("controlNumber");
        cntrlNumber.innerHTML = controlNumber;
        //retrieveViolations(controlNumber);
        controlViolationsGrid.style.visibility = "visible";

    }


    function displayTicketDetails(request) {
        var xml = request.responseText;
        xml = trim(xml);
        var xmlObject = parseXml(xml);

        var ticketData = xmlObject.getElementsByTagName('weighInTicket');
        var scale1, scale2, scale3, scale4, gvm, violation, bridgeId, axleConfig, missingTires;
        if (containsData(ticketData)) {
            for (var i = 0; i < ticketData.length; i++) {
                scale1 = setDocumentSpanValue(ticketData[i], 'scale1Weight', 'scale1', true);
                scale2 = setDocumentSpanValue(ticketData[i], 'scale2Weight', 'scale2', true);
                scale3 = setDocumentSpanValue(ticketData[i], 'scale3Weight', 'scale3', true);
                scale4 = setDocumentSpanValue(ticketData[i], 'scale4Weight', 'scale4', true);
                scale1 = setDocumentSpanValue(ticketData[i], 'axleConfig', 'scale1Axle', false);
                scale2 = setDocumentSpanValue(ticketData[i], 'axleConfig', 'scale2Axle', false);
                scale3 = setDocumentSpanValue(ticketData[i], 'axleConfig', 'scale3Axle', false);
                scale4 = setDocumentSpanValue(ticketData[i], 'axleConfig', 'scale4Axle', false);
                scale1 = setDocumentSpanValue(ticketData[i], '&nbsp;', 'scale1Result', true);
                scale2 = setDocumentSpanValue(ticketData[i], '&nbsp;', 'scale2Result', true);
                scale3 = setDocumentSpanValue(ticketData[i], '&nbsp;', 'scale3Result', true);
                scale4 = setDocumentSpanValue(ticketData[i], '&nbsp;', 'scale4Result', true);
                gvm = setDocumentSpanValue(ticketData[i], 'totalWeight', 'gvm', true);
                violation = setDocumentSpanBooleanValue(ticketData[i], 'violation', 'violation', 'Yes', 'No');
                bridgeId = setDocumentSpanValue(ticketData[i], 'bridgeId', 'bridgeId', false);
                axleConfig = setDocumentSpanValue(ticketData[i], 'axleConfig', 'axleConfig', false);
                axleConfig = setDocumentSpanValue(ticketData[i], 'axleConfig', 'gvmConfig', false);
                missingTires = setDocumentSpanValue(ticketData[i], 'missingTires', 'missingTires', false);
            }
        }
    }


    function setDocumentSpanValue(xmlObject, tag, span, formatNumber) {
        try {
            var spanField = document.getElementById(span);
            var value = xmlObject.getElementsByTagName(tag)[0].firstChild.nodeValue;
            if (formatNumber) {
                var intValue = parseInt(value);
                value = numberToCurrency(intValue, '.', ',', 0);
            }
            spanField.innerHTML = value;
            return !isBlank(value);
        }
        catch (err) {
            return false;
        }
    }

    function setDocumentSpanBooleanValue(xmlObject, tag, span, trueValue, falseValue) {
        try {
            var spanField = document.getElementById(span);
            var value = xmlObject.getElementsByTagName(tag)[0].firstChild.nodeValue;
            var returnValue;
            if (value == 'true') {
                returnValue = trueValue;
            } else {
                returnValue = falseValue;
            }
            spanField.innerHTML = returnValue;
            return !isBlank(value);
        }
        catch (err) {
            return false;
        }
    }

    /**
     * Converts number into currency format
     * @param {number} number   Number that should be converted.
     * @param {string} [decimalSeparator]    Decimal separator, defaults to '.'.
     * @param {string} [thousandsSeparator]    Thousands separator, defaults to ','.
     * @param {int} [nDecimalDigits]    Number of decimal digits, defaults to `2`.
     * @return {string} Formatted string (e.g. numberToCurrency(12345.67) returns '12,345.67')
     */
    function numberToCurrency(number, decimalSeparator, thousandsSeparator, nDecimalDigits) {
        //default values
        decimalSeparator = decimalSeparator || '.';
        thousandsSeparator = thousandsSeparator || ',';
        nDecimalDigits = nDecimalDigits == null ? 2 : nDecimalDigits;

        var fixed = number.toFixed(nDecimalDigits), //limit/add decimal digits
                parts = new RegExp('^(-?\\d{1,3})((?:\\d{3})+)(\\.(\\d{' + nDecimalDigits + '}))?$').exec(fixed); //separate begin [$1], middle [$2] and decimal digits [$4]

        if (parts) { //number >= 1000 || number <= -1000
            return parts[1] + parts[2].replace(/\d{3}/g, thousandsSeparator + '$&') + (parts[4] ? decimalSeparator + parts[4] : '');
        } else {
            return fixed.replace('.', decimalSeparator);
        }
    }

    function isBlank(str) {
        return (!str || /^\s*$/.test(str));
    }

    function containsData(data) {
        if (typeof data !== 'object') {
            if (!!data) {
                return false;
            } else {
                return true;
            }
        } else {
            return true;
        }
    }

</script>
</html>

