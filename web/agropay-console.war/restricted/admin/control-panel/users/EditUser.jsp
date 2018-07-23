<%@ page import="com.mps.security.web.User" %>
<%@ page import="com.mps.security.web.UserUtil" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<html>
<head>
    <title>MPS - Agropay Information System - Edit User Information<c:forEach begin="1"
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
          href="<c:url value="/dhtmlx/dhtmlxToolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">


    <script src="<c:url value="/dhtmlx/common/dhtmlxcontainer.js"/>"></script>
    <script src="<c:url value="/dhtmlx/dhtmlxToolbar/codebase/dhtmlxtoolbar.js"/>"></script>


    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript">

        function echeck(str) {
            var at = "@"
            var dot = "."
            var lat = str.indexOf(at)
            var lstr = str.length
            var ldot = str.indexOf(dot)

            if (str.indexOf(at) == -1 || str.indexOf(at) == 0 || str.indexOf(at) == lstr) {
                return false
            }
            if (str.indexOf(dot) == -1 || str.indexOf(dot) == 0 || str.indexOf(dot) == lstr) {
                return false
            }
            if (str.indexOf(at, (lat + 1)) != -1) {
                return false
            }
            if (str.substring(lat - 1, lat) == dot || str.substring(lat + 1, lat + 2) == dot) {
                return false
            }
            if (str.indexOf(dot, (lat + 2)) == -1) {
                return false
            }
            if (str.indexOf(" ") != -1) {
                return false
            }
            return true;
        }

        function ProcessForm() {
            var a = document.getElementById("firstname").value;
            var c = document.getElementById("surname").value;
            var d = document.getElementById("email").value;
            var e = document.getElementById("cell_phone").value;
            var selectedBranch = document.getElementById("selectedBranch").value;


            if (a == "" || d == "" || c == "" || e == "" || selectedBranch == "") {
                alertDlg(alertpath, 'dvuExclamation', 'Please complete the required fields!', 0, 0, 'dvuOKOnly');
            }
            else {
                if (echeck(d) == false) {
                    alertDlg(alertpath, 'dvuExclamation', 'Please enter a valid e-mail address!', 0, 0, 'dvuOKOnly');
                }
                else {
                    form1.submit();

                    parent.reloadUser(${param.id});
                }
            }
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save and Close", "button_save.gif", null);
            toolbar.setItemToolTip('btnSave', 'Search for a transfer');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Cancel", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Cancel search');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnSave') {
                ProcessForm();
            }
            else if (buttonId == 'btnCancel') {
                parent.closeWindow();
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
    <%
        Long id = new Long(request.getParameter("id"));
        User user = UserUtil.getUser(id.longValue());
        pageContext.setAttribute("user", user);
    %>
    <table class="controlbox" width="100%">
        <tr>
            <td>
                <FIELDSET>
                    <LEGEND>User Details:</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td width="32%" align="right">
                                <label for="firstname"><font size="1" face="Tahoma">First:<em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input class="textfield_effect" type="text" id="firstname" name="firstname" size="30"
                                       value="<c:out value="${user.firstName}"/>" maxlength="50">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="surname"><font size="1" face="Tahoma">Last:<em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input class="textfield_effect" type="text" id="surname" name="surname" size="30"
                                       value="<c:out value="${user.lastName}"/>" maxlength="50">
                        </tr>
                        <tr>
                            <td width="32%" align="right">&nbsp;</td>
                            <td width="68%">&nbsp;</td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="cell_phone"><font size="1" face="Tahoma">Phone:<em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input class="textfield_effect" type="text" id="cell_phone" name="cell_phone" size="18"
                                       value="<c:out value="${user.phoneNumber}"/>" maxlength="50">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="email"><font size="1" face="Tahoma">E-mail:<em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input class="textfield_effect" type="text" id="email" name="email" size="30"
                                       value="<c:out value="${user.email}"/>" maxlength="50">
                                <font color="#FF0000" size="3"></font>
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="selectedBranch"><font size="1" face="Tahoma">Location<em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <select class="textfield_effect" id="selectedBranch" name="selectedBranch">
                                    <sql:setDataSource dataSource="jdbc/ads"/>
                                    <sql:query var="locationData">
                                        select * from locations where active = true order by locationName
                                    </sql:query>
                                    <option value="">Select Location</option>
                                    <c:forEach items="${locationData.rows}" var="location">
                                        <c:set var="selected" value=""/>
                                        <c:if test="${location.locationId == user.locationId}">
                                            <c:set var="selected" value="SELECTED"/>
                                        </c:if>
                                        <option value="<c:out value="${location.locationId}"/>" <c:out
                                                value="${selected}"/>><c:out value="${location.locationName}"/></option>
                                    </c:forEach>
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
    var toolbar = new dhtmlXToolbarObject("toolbarObj");

    setupToolBar(toolbar);
</script>
</html>