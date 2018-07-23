<%@ page import="com.mps.transfers.domain.business.AddressController" %>
<%@ page import="com.mps.transfers.domain.business.SecurityController" %>
<%@ page import="com.mps.transfers.security.web.views.Location" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>


<%
    User user = null;
    Location location = null;
    boolean hasCashBox = false;
    try {

        Long id = new Long(request.getParameter("id"));
        user = SecurityController.getInstance().getUserById(id);
        location = AddressController.getInstance().getLocationById(user.getLocationId());

        hasCashBox = user.isManagesCashbox();
    } catch (Exception ex) {
        ex.printStackTrace();
    }

    pageContext.setAttribute("user", user);
    pageContext.setAttribute("location", location);
    pageContext.setAttribute("hasCashBox", hasCashBox);
%>
<html>
<head>
    <title>Agility Dataflow Systems QueueMaster - Edit User Information<c:forEach begin="1"
                                                                                  end="200">&nbsp;</c:forEach></title>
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

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>


    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        function echeck(str) {
            var at = "@";
            var dot = ".";
            var lat = str.indexOf(at);
            var lstr = str.length
            var ldot = str.indexOf(dot);

            if (str.indexOf(at) == -1 || str.indexOf(at) == 0 || str.indexOf(at) == lstr) {
                return false;
            }
            if (str.indexOf(dot) == -1 || str.indexOf(dot) == 0 || str.indexOf(dot) == lstr) {
                return false;
            }
            if (str.indexOf(at, (lat + 1)) != -1) {
                return false;
            }
            if (str.substring(lat - 1, lat) == dot || str.substring(lat + 1, lat + 2) == dot) {
                return false;
            }
            if (str.indexOf(dot, (lat + 2)) == -1) {
                return false;
            }
            if (str.indexOf(" ") != -1) {
                return false;
            }
            return true;
        }

        function serviceNumberExists(serviceNumber) {
            var url = '<c:url value="ActionServiceNumberExists.jsp"/>?serviceNumber=' + serviceNumber + "&userId=${user.userId}";
            var ajaxRequest = GetBrowserXMLHttpRequest();

            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();

                    var splitResponse = response.split("*");
                    if (splitResponse.length > 1) {
                        var exists = splitResponse[0];
                        var assignee = splitResponse[1];
                        exists = exists.trimAll();
                        if (exists == 'true') {

                            alertDlg(alertPath, 'dvuExclamation', 'Service Number is already assigned to another user[' + assignee + ']', 0, 0, 'dvuOKOnly');
                            return;
                        } else {
                            form1.submit();

                            //parent is viewUser.jsp
                            parent.reloadUser(${param.id});

                        }
                    }

                }

            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function ProcessForm() {
            parent.progressOn();
            var a = document.getElementById("firstName").value;
            var c = document.getElementById("surname").value;
            var d = document.getElementById("email").value;
            var e = document.getElementById("cell_phone").value;
            var f = document.getElementById("service_number").value;

            if (a == "" || d == "" || c == "" || e == "" || f == "") {
                alertDlg(alertPath, 'dvuExclamation', 'Please complete the required fields!', 0, 0, 'dvuOKOnly');
            }
            else {
                if (!echeck(d)) {
                    alertDlg(alertPath, 'dvuExclamation', 'Please enter a valid e-mail address!', 0, 0, 'dvuOKOnly');
                }
                else {

                    serviceNumberExists(f);
                    parent.progressOff();
                }
            }
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save and Close", "save.png", null);
            toolbar.setItemToolTip('btnSave', 'Save & Close');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Cancel", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Cancel edit');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnSave') {
                ProcessForm();
            }
            else if (buttonId == 'btnCancel') {
                parent.closeTaskModule();
            }
        }
    </script>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<form action="ActionSavePersonalInfo.jsp" method="post" name="form1">
    <input type="hidden" name="id" value="<c:out value="${param.id}"/>">

    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>

    <table class="controlbox" width="100%">
        <tr>
            <td>
                <FIELDSET>
                    <LEGEND>User Details:</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td align="right">
                                <label for="firstname"><font size="1" face="Tahoma">First:<em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td>
                                <input class="textfield_effect" type="text" id="firstname" name="firstname" size="30"
                                       value="<c:out value="${user.firstName}"/>" maxlength="50">
                            </td>
                            <td align="right">
                                <label for="surname"><font size="1" face="Tahoma">Last:<em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td>
                                <input class="textfield_effect" type="text" id="surname" name="surname" size="30"
                                       value="<c:out value="${user.lastName}"/>" maxlength="50">
                            </td>
                        </tr>
                        <tr>
                            <td align="right">
                                <label for="cell_phone"><font size="1" face="Tahoma">Phone:<em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td>
                                <input class="textfield_effect" type="text" id="cell_phone" name="cell_phone" size="30"
                                       value="<c:out value="${user.phoneNumber}"/>" maxlength="50">
                            </td>
                            <td align="right">
                                <label for="service_number"><font size="1" face="Tahoma">Service #:<em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td>
                                <input class="textfield_effect_read_only" type="text" id="service_number"
                                       name="service_number"
                                       size="30" readonly="true"
                                       value="<c:out value="${user.serviceNumber}"/>" maxlength="50">
                            </td>
                            <%--<c:choose>
                                <c:when test="${hasCashBox && user.mobileEnabled && user.active}">
                                    <td>
                                        <input class="textfield_effect" type="text" id="service_number"
                                               name="service_number"
                                               size="30"
                                               value="<c:out value="${user.serviceNumber}"/>" maxlength="50">
                                    </td>
                                </c:when>
                                <c:otherwise>
                                    <td>
                                        <input class="textfield_effect" type="text" id="service_number"
                                               name="service_number"
                                               size="30" readonly="true"
                                               value="<c:out value="${user.serviceNumber}"/>" maxlength="50">
                                    </td>
                                </c:otherwise>
                            </c:choose>--%>

                        </tr>
                        <tr>
                            <td align="right">
                                <label for="email"><font size="1" face="Tahoma">E-mail:<em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td>
                                <input class="textfield_effect" type="text" id="email" name="email" size="40"
                                       value="<c:out value="${user.email}"/>">
                                <font color="#FF0000" size="3"></font>
                            </td>

                            <td align="right">
                                <label for="selectedBranch"><font size="1" face="Tahoma">Location:&nbsp;</font></label>
                            </td>
                            <td>
                                <label id="selectedBranch"><font size="1" face="Tahoma">${location.locationName}</font></label>
                                <%--<select class="textfield_effect" id="selectedBranch" name="selectedBranch">--%>
                                <%--<sql:setDataSource dataSource="jdbc/ads"/>--%>
                                <%--<sql:query var="locationData">--%>
                                <%--select * from locations where active = true order by locationName--%>
                                <%--</sql:query>--%>
                                <%--<option value="">Select Location</option>--%>
                                <%--<c:forEach items="${locationData.rows}" var="location">--%>
                                <%--<c:set var="selected" value=""/>--%>
                                <%--<c:if test="${location.locationId == user.locationId}">--%>
                                <%--<c:set var="selected" value="SELECTED"/>--%>
                                <%--</c:if>--%>
                                <%--<option value="<c:out value="${location.locationId}"/>" <c:out--%>
                                <%--value="${selected}"/>><c:out value="${location.locationName}"/></option>--%>
                                <%--</c:forEach>--%>
                                <%--</select>--%>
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
    var toolbar = new dhtmlXToolbarObject("toolbarObj");
    setupToolBar(toolbar);
    parent.progressOff();
</script>
</html>