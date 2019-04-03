<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Customer" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<html>
<head>
    <title>Agility Dataflow Systems - QueueMaster - Edit Customer Information<c:forEach begin="1"
                                                                                        end="200">&nbsp;</c:forEach></title>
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


    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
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

        function reloadCustomer(roleId) {
            parent.reloadCustomer(roleId);
        }

        function makeServerCall(url, isSubmit) {
            var myParent = parent;
            var isProceed = false;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {

                if (ajaxRequest.readyState == 4) {
                    if (!isSubmit) {
                        closeWindow();
                    }
                    else {
                        myParent.reloadCustomer(document.getElementById("id").value);
                    }

                    isProceed = true;
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function ProcessForm() {
            if (document.form1.onsubmit()) {
                var customerName = document.getElementById("customerName").value;
                var id = document.getElementById("id").value;
                var priority = document.getElementById("priority").value;
                var submitUrl = "ActionSaveCustomerInfo.jsp?update=true&id=" + id + "&customerName=" + customerName + "&priority=" + priority;
                makeServerCall(submitUrl, true);

            }
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save and Close", "save.png", null);
            toolbar.setItemToolTip('btnSave', 'Save customer');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Cancel", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Cancel search');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function setPriority(priority) {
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
    <input type="hidden" id="id" name="id" value="<c:out value="${param.id}"/>">
    <input type="hidden" name="modules" value="">
    <input type="hidden" name="action" value="update">
    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <%
        Customer customer = null;
        try {
            Long id = new Long(request.getParameter("id"));
            customer = ConsoleApplicationCore.getInstance().getCustomer(id);
        } catch (Exception ex) {
            ex.printStackTrace();
        }

        pageContext.setAttribute("customer", customer);
    %>
    <table class="controlbox" width="100%" height="100%">
        <tr valign="top">
            <td>
                <FIELDSET style="padding-bottom:150px;">
                    <LEGEND>Customer Details :</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td width="40%" align="right">
                                <label id="customerNameLabel"
                                       for="customerName">
                                    Customer Name: <font color="#FF0000" size="1"><b><font size="1">*</font></b></font>&nbsp;</label>
                            </td>
                            <td width="65%" align="left">
                                <input type="text"
                                       name="customerName"
                                       id="customerName"
                                       size="50"
                                       value="<c:out value="${customer.customerName}"/>" maxlength="50">
                            </td>
                        </tr>
                        <tr>
                            <td width="40%" align="right">
                                <label id="priorityLabel"
                                       for="priority">Customer Priority: <font color="#FF0000" size="1"><b><font
                                        size="1">*</font></b></font>&nbsp;</label></td>
                            <td>
                                <select id="priority" name="priority" size="1">
                                    <option value="0">Select Priority</option>
                                    <option value="3">Priority 1</option>
                                    <option value="2">Priority 2</option>
                                    <option value="1">Priority 3</option>
                                </select>
                            </td>
                        </tr>
                    </table>
                </FIELDSET>
            </td>
        </tr>
    </table>
</form>
<iframe name="codeframe" src=""
        style="position: absolute; top: 0px; left: 0px; width: 0; height: 0; display: none;"></iframe>
</body>
<script>
    var toolbar = new dhtmlXToolbarObject("toolbarObj");

    setupToolBar(toolbar);
    setPriority('${customer.priority}');
    var frmValidator = new Validator("form1");

    frmValidator.addValidation("customerName", "req", "Please enter the customer's name");
    frmValidator.addValidation("priority", "req", "Please select the customer's priority");
</script>
</html>