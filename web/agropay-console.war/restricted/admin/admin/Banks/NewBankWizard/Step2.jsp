<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.lafarge.qms.persistence.security.views.User" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    String baseURL = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString();
    String url = baseURL + "/resources/customer/create/form";
    pageContext.setAttribute("target", url);
    pageContext.setAttribute("currentUser", currentUser);

%>

<head>
    <title>QMaster - New Customer Registration Wizard <c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>BODY {
        border: 0;
        margin: 0;
        cursor: default;
    }</style>
    <script language="javascript" src="<c:url value="/javascript/BitmapButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        function document

        .onkeydown()
        {
            var ev = window.event;
            var key = ev.keyCode;
            var tag = ev.srcElement.tagName.toLowerCase();

            if (key == 13) {
                ev.returnValue = false;
                next();
            }
        }


        function next() {
            document.step2.submit();
            parent.loadCustomersGrid();
            closeWindow();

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
                        myParent.reloadRegion(document.getElementById("id").value);
                    }

                    isProceed = true;
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function createRole(roleName, modules) {
            document.step2.roleCode.value = roleName;
            document.step2.accessModules.value = modules;
            document.step2.submit();
            closeWindow();
        }

        function closeWindow() {
            parent.closeWindow();
        }


    </script>
</head>
<body background="<c:url value="/images/body_fill.gif"/>" bgcolor="#FFFFFF" text="#000000" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<form name="step2" method="post" action="${target}">
    <input type="hidden" name="createdBy" id="createdBy" value="${currentUser.userId}">

    <table class="controlbox" style="border: 0px; border-bottom: 1px gray solid; height: 350px;" width="100%" border="0"
           cellspacing="0" cellpadding="0">
        <tr bgcolor="#FFFFFF" valign="middle">
            <td colspan="2" height="67" valign="middle">
                <br>
                <blockquote><p>
                    <b>ADS - New Customer Registration.&nbsp;&nbsp;(Step 2 of 3)</b>
                    <br>
                    &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Defining the Customer.
                </p></blockquote>
            </td>
        </tr>
        <tr bgcolor="gray">
            <td colspan="2" height="1"></td>
        </tr>
        <tr bgcolor="white">
            <td colspan="2" height="1"></td>
        </tr>
        <tr>
            <td width="164" height="250" valign="top">
                <div align="center"><img style="border: 1px inset"
                                         src="<c:url value="/images/modIcons/addUserWizard.gif"/>" width="134"
                                         height="250"></div>
            </td>
            <td height="100" valign="top">
                <table width="95%" border="0" cellspacing="0" cellpadding="0" align="center">
                    <tr>
                        <td colspan="2">
                            <b>This Customer needs to be assigned a priority.</b>
                            <br>
                            Select Customer priority from the list below, with 3 being the highest, and 1 being the
                            lowest.
                            <br><br>
                        </td>
                    </tr>
                    <tr>
                        <td width="30%" align="right">
                            <label id="customerLabel"
                                   for="customerName">Customer Name:<font color="#FF0000" size="1"><b><font
                                    size="1">*</font></b></font>&nbsp;</label></td>
                        <td width="70%" align="left">
                            <input type="text"
                                   name="customerName"
                                   id="customerName"
                                   size="40"
                                   onfocus="highlight(event);"
                                   value="<c:out value="${cookie.NewCustomerName.value}"/>" maxlength="40">

                        </td>
                    </tr>
                    <tr>
                        <td width="25%" align="right">
                            <label id="priorityLabel"
                                   for="priority">Customer Priority: <font color="#FF0000" size="1"><b><font
                                    size="1">*</font></b></font>&nbsp;</label></td>
                        <td>
                            <select style="width:100px" id="priority" name="priority" size="1">
                                <option value="0">Select Priority</option>
                                <option value="1">Priority 1</option>
                                <option value="2">Priority 2</option>
                                <option value="3">Priority 3</option>
                            </select>
                        </td>
                    </tr>
                </table>
                <p>&nbsp;</p>
            </td>
        </tr>
    </table>
    <table border="0" cellspacing="0" cellpadding="0" align="right" width="100%">
        <tr>
            <td style="padding-right: 6px; padding-top: 9px">
                <table border="0" cellspacing="0" cellpadding="0" align="right">
                    <tr onclick="closeWindow();" ONMOUSEDOWN="switchpress(event.toElement)"
                        ONMOUSEOVER="switchon(event.toElement)" ONMOUSEOUT="switchoff(event.toElement)">
                        <td><img src="<c:url value="/images/buttons/button_left.gif"/>"></td>
                        <td class="cursortext" background="<c:url value="/images/buttons/button_middle.gif"/>"><span>&nbsp;&nbsp;Close&nbsp;&nbsp;</span>
                        </td>
                        <td><img src="<c:url value="/images/buttons/button_right.gif"/>"></td>
                    </tr>
                </table>
                <table border="0" cellspacing="0" cellpadding="0" align="right">
                    <tr onclick="next();" ONMOUSEDOWN="switchpress(event.toElement)"
                        ONMOUSEOVER="switchon(event.toElement)" ONMOUSEOUT="switchoff(event.toElement)">
                        <td><img src="<c:url value="/images/buttons/button_left.gif"/>"></td>
                        <td class="cursortext" background="<c:url value="/images/buttons/button_middle.gif"/>"><span>&nbsp;&nbsp;Submit&nbsp;&nbsp;</span>
                        </td>
                        <td><img src="<c:url value="/images/buttons/button_right.gif"/>"></td>
                    </tr>
                </table>
            </td>
        </tr>
        <iframe name="codeframe" src="<c:url value="${iFrameSrc}" />"
                style="position: absolute; top: 0px; left: 0px; width: 0; height: 0; display: none;"></iframe>

    </table>
</form>
<script type="text/javascript">
    /*
     var frmValidator = new Validator("step2");
     frmValidator.addValidation("customerName", "req", "Please enter the customer name.");
     frmValidator.addValidation("priority", "req", "Please select the priority.");
     */
    document.getElementById("customerName").focus();


</script>
</body>
</html>