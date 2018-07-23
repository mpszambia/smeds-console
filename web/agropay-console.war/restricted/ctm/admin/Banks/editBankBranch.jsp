<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.BankBranch" %>
<%@ page import="com.ads.agropay.persistence.views.Town" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<html>
<head>
    <title>Branch Edit Screen</title>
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
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        var assignedModules = new Array();

        function handleModule(element) {
            <%--use an associative array to store selected roles--%>
            var value = element.value;
            var id = element.id;
            if (element.checked) {
                assignedModules["" + id + ""] = value;
            } else {
                assignedModules["" + id + ""] = null;
            }
        }

        function reloadRegion(regionId) {
            parent.reloadRegion(regionId);
        }

        function makeServerCall(url, isSubmit) {
            var isProceed = false;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    if (!isSubmit) {
                        closeWindow();
                    } else {
                        refreshParentGrid();
                        parent.closeWindow();
                    }
                    isProceed = true;
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function ProcessForm() {
            if (document.form1.onsubmit()) {
                var branchName = document.getElementById("branchName").value;
                var townId = document.getElementById("townId").value;
                var branchId = document.getElementById("branchId").value;
                var state = document.getElementById("state").value;

                var submitUrl = "actionSaveBranchInfo.jsp?state=" + state + "&action=update&branchId=" + branchId + "&branchName=" + branchName + "&townId=" + townId;
                makeServerCall(submitUrl, true);
            }

        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save and Close", "save.png", null);
            toolbar.setItemToolTip('btnSave', 'Save Region of Delivery');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Cancel", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Cancel search');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function addServiceLink(priority) {
            document.getElementById("priority").value = priority;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnSave') {
                ProcessForm();
            }
            else if (buttonId == 'btnCancel') {
                parent.closeWindow();
            }
        }

        /**
         * Parent is ViewRole.jsp
         */
        function refreshParentGrid() {
            parent.refreshParentGrid();
        }

        /**
         * Parent is ViewRole.jsp
         */
        function closeWindow() {
            parent.closeWindow();
        }
    </script>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<form action="#" method="post" name="form1">
    <input type="hidden" id="branchId" name="branchId" value="${param.branchId}">
    <input type="hidden" name="action" value="update">
    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <%
        BankBranch bankBranch = null;
        List<Town> towns = null;
        long townId = -1;

        try {
            String branchId = request.getParameter("branchId");
            bankBranch = ConsoleApplicationCore.getInstance().getBankBranchResource().getById(Long.valueOf(branchId)).getPayload();
            towns = ConsoleApplicationCore.getInstance().getTownResource().getAllTowns().getPayload().getValues();
            Town currentTown = bankBranch.getTown();
            if (currentTown != null) {
                townId = currentTown.getTownId();
            }
        } catch (Exception ex) {
            ex.printStackTrace();
        }

        pageContext.setAttribute("bankBranch", bankBranch);
        pageContext.setAttribute("towns", towns);
        pageContext.setAttribute("currentTownId", townId);
        pageContext.setAttribute("selected", "SELECTED");
    %>
    <table class="controlbox" width="100%" height="80%">
        <tr valign="top">
            <td>
                <FIELDSET>
                    <LEGEND>${bankBranch.branchName} Branch Details :</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td width="25%" align="right">
                                <label id="regionNameLabel"
                                       for="branchName">
                                    Branch Name: <font color="#FF0000" size="1"><b><font size="1">*</font></b></font>&nbsp;</label>
                            </td>
                            <td width="75%" align="left">
                                <input type="text"
                                       name="branchName"
                                       id="branchName"
                                       size="50"
                                       value="${bankBranch.branchName}"
                                       maxlength="50">
                            </td>
                        </tr>
                        <tr>
                            <td width="25%" align="right">
                                <label id="townLabel"
                                       for="townId">Town: <font color="#FF0000" size="1"><b><font size="1">*</font></b></font>&nbsp;</label>
                            </td>
                            <td>
                                <select style="width:100px" id="townId" name="townId" size="1">
                                    <c:forEach items="${towns}" var="town">
                                        <c:set var="selected" value=""/>
                                        <c:if test="${town.townId == bankBranch.town.townId}">
                                            <c:set var="selected" value="SELECTED"/>
                                        </c:if>
                                        <option value="${town.townId}" ${selected}>${town.townName}</option>
                                    </c:forEach>
                                </select>
                            </td>
                        </tr>
                        <tr>
                            <td width="25%" align="right">
                                <label id="stateLabel"
                                       for="state">Active: <font color="#FF0000" size="1"><b><font size="1">*</font></b></font>&nbsp;</label>
                            </td>
                            <td>
                                <select style="width:100px" id="state" name="state" size="1">
                                    <c:choose>
                                        <c:when test="${bankBranch.active}">
                                            <option value="true" SELECTED>Yes</option>
                                            <option value="false">No</option>
                                        </c:when>
                                        <c:otherwise>
                                            <option value="false" SELECTED>No</option>
                                            <option value="true">Yes</option>
                                        </c:otherwise>
                                    </c:choose>
                                </select>
                            </td>
                        </tr>
                    </table>
                </FIELDSET>
            </td>
        </tr>
    </table>
</form>
</body>
<script>
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);
    var frmValidator = new Validator("form1");
    frmValidator.addValidation("branchName", "req", "Please enter the branch name");

</script>
</html>