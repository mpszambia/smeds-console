<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<html>
<%
    User user = (User) session.getAttribute(User.class.getName());
    pageContext.setAttribute("user", user);
%>
<head>
    <title>MPS - Agropay Information System - Edit User Information<c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        BODY {
            border: 0;
            margin: 0;
            cursor: default;
        }
    </style>
    <link rel=stylesheet href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.css"/>" type="text/css">
    <link rel=stylesheet href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/skins/material/dhtmlx.css"/>" type="text/css">
    <link rel=stylesheet href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/skins/skyblue/dhtmlx.css"/>" type="text/css">
    <script language="javascript" src="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript">

        function echeck(str) {
            var at = "@";
            var dot = ".";
            var lat = str.indexOf(at);
            var lstr = str.length;
            var ldot = str.indexOf(dot);

            if (str.indexOf(at) === -1 || str.indexOf(at) === 0 || str.indexOf(at) === lstr) {
                return false
            }
            if (str.indexOf(dot) === -1 || str.indexOf(dot) === 0 || str.indexOf(dot) === lstr) {
                return false
            }
            if (str.indexOf(at, (lat + 1)) !== -1) {
                return false
            }
            if (str.substring(lat - 1, lat) === dot || str.substring(lat + 1, lat + 2) === dot) {
                return false
            }
            if (str.indexOf(dot, (lat + 2)) === -1) {
                return false
            }
            if (str.indexOf(" ") !== -1) {
                return false
            }
            return true;
        }

        function ProcessForm() {
            var a = document.getElementById("fname").value;
            var c = document.getElementById("lname").value;
            var d = document.getElementById("email").value;
            var e = document.getElementById("cellphone").value;
            var locationId = document.getElementById("locationId").value;


            if (a === "" || d === "" || c === "" || e === "" || locationId === "") {
                alert("Please complete the required fields!");
            }
            else {
                if (echeck(d) === false) {
                    alert("Please enter a valid e-mail address!");
                }
                else {
                    saveUser();
                }
            }
        }

        function saveUser(){

            /*
           var fname = contactForm.getItemValue("fname");
            var lname = contactForm.getItemValue("lname");
            var uname = contactForm.getItemValue("uname");
            var cellphone = contactForm.getItemValue("cellphone");
            var email = contactForm.getItemValue("email");
            var organizationId = organizationsCombo.getSelectedValue();
            var locationId = locationsCombo.getSelectedValue();
            */

            var fname = document.getElementById("fname").value;
            var lname = document.getElementById("lname").value;
            var email = document.getElementById("email").value;
            var cellphone = document.getElementById("cellphone").value;
            var organizationId = document.getElementById("organizationId").value;
            var e = document.getElementById("locationId");
            var locationId = e.options[e.selectedIndex].value;


            var url = "<c:url value="./actions/ActionSavePersonalInfo.jsp"/>?fname=" + fname + "&lname=" + lname + "&uname=none&cellphone=" + cellphone + "&email=" + email + "&organizationId=" + organizationId + "&locationId=" + locationId + "&update=true";
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState === 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code === '0') {
                            //update successful, refresh grid
                            parent.reloadUser(${param.id});
                        } else {
                            //not successful with update, notify user
                            alert(resultList[1]);
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }


        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save and Close", "data_disk.gif", null);
            toolbar.setItemToolTip('btnSave', 'Search for a user');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Cancel", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Cancel search');
            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnSave') {
                ProcessForm();
            }
            else if (buttonId === 'btnCancel') {
                parent.closeWindow();
            }
        }
    </script>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<form action="actions/ActionSavePersonalInfo.jsp" method="post" name="form1">
    <input type="hidden" name="id" value="${param.id}">
    <input type="hidden" name="organizationId" id="organizationId" value="${user.organizationId}">
    <input type="hidden" name="update" value="true">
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
                            <td width="32%" align="right">
                                <label for="fname"><font size="1" face="Tahoma">First:<em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input class="textfield_effect" type="text" id="fname" name="fname" size="30"
                                       value="${user.firstName}" maxlength="50">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="lname"><font size="1" face="Tahoma">Last:<em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input class="textfield_effect" type="text" id="lname" name="lname" size="30"
                                       value="${user.lastName}" maxlength="50">
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="cellphone"><font size="1" face="Tahoma">Phone:<em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input class="textfield_effect" type="text" id="cellphone" name="cellphone" size="18"
                                       value="${user.phoneNumber}" maxlength="50">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="email"><font size="1" face="Tahoma">E-mail:<em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input class="textfield_effect" type="text" id="email" name="email" size="30"
                                       value="${user.email}" maxlength="50">
                                <font color="#FF0000" size="3"></font>
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="locationId"><font size="1" face="Tahoma">Location<em><font color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <select class="textfield_effect" id="locationId" name="locationId">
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
                                        <option value="${location.locationId}" ${selected}>${location.locationName}</option>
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
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);
</script>
</html>