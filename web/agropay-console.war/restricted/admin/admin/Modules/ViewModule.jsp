<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.rda.bridgeflow.console.ConsoleApplicationCore" %>
<%@ page import="com.ads.rda.bridgeflow.persistence.artefacts.security.Module" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<html>
<head>
    <title>RDA</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style type="text/css">
        BODY {
            border: 0;
            margin: 0;
            cursor: default;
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
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/gen_Validatorv31.js" />"></script>
    <script type="text/javascript" language="JavaScript">

        var receiveLimitNotExceeded = false;
        var launchWinDhxWins, launchWinDhtmlxWin;
        var myparent;

        function printControl(type) {

            myparent = parent;

            var transferNumber = '${tranx}';
            var transferId =${transferId};
            var page = '';
            page = '<c:url value="/restricted/modules/transfers/ReceiptPrint.jsp"/>?type=' + type + '&transferNumber=' + transferNumber + '&module=${module}&transferId=${transfer.transferId}';

            //now mark the transfer as having been printed if it requires printing

            <c:if test="${requiresRecipientReceiptPrint && (!transferExpired || requiresReversal)}">
            var contextUrl = 'controlModuleContext.jsp?refresh=true';
            var url = "";

            if (${module == 'offline'}) {
                var disbursementLocationId = document.viewControlForm.disbursementLocationId.value;
                var consultantId = document.viewControlForm.consultantId.value;

                url = "<c:url value="${receiptPrintedCall}?transferId=${transferId}"/>&transferNumber=${tranx}&disbursementLocationId=" + disbursementLocationId + "&consultantId=" + consultantId + "&module=${module}";
            }
            else {
                parent.loadNoContext(contextUrl);
                url = "<c:url value="${receiptPrintedCall}?transferId=${transferId}&module=${module}"/>";
            }

            if (${module != 'lifecycle' && module != 'archives'}) {
                makeServerCall(url);

                if (${module == 'lifecycle'}) {
                    /**
                     * The parent is display_loading_lifecycle.jsp
                     */
                    myparent.reload(transferNumber);
                }
                else if (${module == 'disburse' || module =='reversal'}) {
                    /**
                     * The parent is sub_disburse.jsp or sub_reversal.jsp
                     */
                    myparent.refreshGrid(transferNumber);
                }
                else if (${module == 'offline'}) {

                    myparent.loadDisbursementTransferGrid(transferNumber, false);
                    toolbar.addButton('btnDisburse', 0, "Disburse", "cashier.png", "cashier.png");
                    toolbar.setItemToolTip('btnDisburse', 'Disburse funds');
                    toolbar.addSeparator("sep1", 1);

                    toolbar.hideItem('btnRedirect');
                    toolbar.hideItem('sep3');

                    document.getElementById("activeConsultantsRow").style.display = "none";

                }
                else {
                    refreshParentGrid('${tranx}', '${searchField}', '${searchMode}');
                }
            }

            </c:if>
            launchWin(830, 580, page, 0, window, true);

        }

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
         * Initiates a cancellation of the displayed transfer
         */

        function allowReceiptPrint(recipient) {
            printControl(recipient);
        }


        /**
         * Initiates the sending of a transfer from the source branch
         * to the destination branch
         */
        function dispatchTransfer() {

            var btn = document.getElementById("btnDispatch");
            toolbar.disableItem('btnDispatch');

            if (document.viewControlForm.onsubmit()) {
                document.viewControlForm.submit();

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
            if (document.viewControlForm.onsubmit()) {
                document.viewControlForm.submit();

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
        function editControl() {
            var transferId = document.getElementById("transferId").value;
            var url = '<c:url value="/restricted/modules/transfers/new/newTransfer.jsp"/>?state=';
            window.location.replace(url);
            editControl = blockIt();
            return false;
        }


    </script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/css/style.css"/>"/>
    <script type="text/javascript">


        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");

            toolbar.addButton('btnEdit', 2, "Edit", "edit.gif", "edit.gif");
            toolbar.setItemToolTip('btnEdit', 'Edit Transfer');
            toolbar.addSeparator("sep3", 3);


            /* toolbar.addButton('btnPrint', 4, "Print", "printer.png", "printer.png");
             toolbar.setItemToolTip('btnPrint', 'Print Transfer');
             toolbar.addSeparator("sep5", 5);

             toolbar.addButton('btnCancel', 6, "Delete", "garbage.png", "garbage.png");
             toolbar.setItemToolTip('btnCancel', 'Delete Transfer');
             toolbar.addSeparator("sep7", 7);*/

            toolbar.addButton('btnClose', 6, "Close", "button_close.gif", "button_cancel.gif");
            toolbar.setItemToolTip('btnClose', 'Close');
            toolbar.attachEvent("onClick", onButtonClick);
        }


        function onButtonClick(buttonId) {
            switch (buttonId) {
                case "btnSubmit": {
                    submitTransferForApproval();
                }
                    break;
                case "btnEdit": {
                    editControl();
                }
                    break;
                case "btnDispatch": {
                    dispatchTransfer();
                }
                    break;


                case "btnCancel": {
                    cancelTransfer();
                }
                    break;

                case "btnReverse": {

                    if (alertDlg(alertPath, 'dvuQuestion', ' Are you sure you want to reverse the LFR?.', 310, 170, 'dvuYesNo', "", true) == 'yes') {

                        reverseFunds();
                    }
                }
                    break;

                case "btnClose": {

                    parent.loadNoContext();
                }
                    break;
            }
        }

        function onChange() {
            var consultantId = document.viewControlForm.activeConsultants.value;
            var disbursementLocationId = document.viewControlForm.disbursementLocationId.value;
            document.viewControlForm.consultantId.value = consultantId;
        }

    </script>
    <%


        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        String moduleCode = request.getParameter("id");
        Module module = ConsoleApplicationCore.getInstance().getModule(moduleCode);
        String status = module.getActive() ? "Active" : "Inactive";


        pageContext.setAttribute("module", module);
        pageContext.setAttribute("currentUser", currentUser);
        pageContext.setAttribute("status", status);

    %>

</head>
<body>
<div id="divControlForm" style="position:absolute; width:100%; height:100%; overflow:auto; visibility:visible;">
    <form action="#" name="viewControlForm" id="viewControlForm" class="mpsform">
        <c:set var="iFrameSrc" value="/html/blank.html"/>
        <c:set var="dateFormat" value="dd MMM yyyy"/>
        <iframe name="codeframe" src="<c:url value="${iFrameSrc}" />"
                style="position: absolute; top: 0px; left: 0px; width: 0; height: 0; display:none"></iframe>
        <%--place toolbar here--%>
        <div id="toolBarObj"></div>
        <%--end toolbar--%>
        <%--start form here--%>
        <table style="width: 100%;height: 100%">
            <tr>
                <td td width="40%" valign="top">
                    <table id="driverDetailsTable" style="width: 40%;height: 60%">
                        <tr>
                            <td width="35%" valign="top">
                                <fieldset style="width:100%;height:40%;margin-left:8pt;">
                                    <LEGEND>Module Details</LEGEND>
                                    <hr width="100%" size="1" style="color:green;" align="center">
                                    <table>
                                        <tr>
                                            <td align="left">
                                                <label><font size="1" face="Tahoma"><b>Module Code</b>:</font></label>
                                                <label><font size="1" face="Tahoma"><c:out
                                                        value="${module.moduleCode}"/></font></label>

                                            </td>
                                        </tr>
                                        <tr>
                                            <td align="left">
                                                <label><font size="1" face="Tahoma"><b>Module Name</b>:</font></label>
                                                <label><font size="1" face="Tahoma"><c:out
                                                        value="${module.moduleName}"/></font></label>

                                            </td>
                                        </tr>
                                        <tr>
                                            <td align="left">
                                                <label><font size="1" face="Tahoma"><b>Module Status</b>:</font></label>
                                                <label><font size="1" face="Tahoma"><c:out
                                                        value="${status}"/></font></label>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td align="left">
                                                <label><font size="1" face="Tahoma"><b>Module Icon</b>:</font></label>
                                                <label><font size="1" face="Tahoma">${module.moduleIcon}</font></label>
                                            </td>

                                        </tr>
                                        <tr>
                                            <td align="left">
                                                <label><font size="1" face="Tahoma"><b>Module Url</b>:</font></label>
                                                <label><font size="1" face="Tahoma">${module.moduleUrl}</font></label>
                                            </td>

                                        </tr>
                                        <tr>
                                            <td align="left">
                                                <label><font size="1" face="Tahoma"><b>Module Display
                                                    Load</b>:</font></label>
                                                <label><font size="1"
                                                             face="Tahoma">${module.displayOrder}</font></label>
                                            </td>

                                        </tr>
                                    </table>
                                </FIELDSET>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </form>
</div>
</body>
<script type="text/javascript">
    var toolbar = new dhtmlXToolbarObject("toolbarObj");
    setupToolBar(toolbar);
</script>
</html>

