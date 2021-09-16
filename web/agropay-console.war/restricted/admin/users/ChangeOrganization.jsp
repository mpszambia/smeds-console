<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<html>
<%
    User user = (User) session.getAttribute(User.class.getName());
    Organization organization = ConsoleApplicationCore.getInstance().getOrganizationResource().getOrganizationById(user.getOrganizationId()).getPayload();

    pageContext.setAttribute("user", user);
    pageContext.setAttribute("organization", organization);
%>
<head>
    <title>MPS - Agropay Information System - Change Organization<c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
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


        function loadOrganizationLocations(organizationId) {
            //save this field
            var locationIdField = document.getElementById("locationId");
            removeOptions(locationIdField);
            var submitUrl = "<c:url value='data/getOrganizationLocationsForSelect.jsp'/>?organizationId=" + organizationId;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState === 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        var json = resultList[1];
                        if (code === '0') {
                            //update successful, refresh satellite grid
                            var organizations = JSON.parse(json);
                            var arr = [];
                            for (var x in organizations) {
                                arr.push(organizations[x]);
                            }

                            var opt = document.createElement('option');
                            opt.value = "";
                            opt.innerHTML = "-Select Location-";
                            locationIdField.appendChild(opt);
                            var arrayLength = arr.length;
                            for (var i = 0; i < arrayLength; i++) {
                                opt = document.createElement('option');
                                opt.value = arr[i].id;
                                opt.innerHTML = arr[i].name;
                                locationIdField.appendChild(opt);
                            }
                        } else {
                            //not successful with update, notify user
                        }
                    }

                }
            };
            ajaxRequest.open("GET", submitUrl, true);
            ajaxRequest.send(null);

        }


        function removeOptions(selectbox) {
            var i;
            for (i = selectbox.options.length - 1; i >= 0; i--) {
                selectbox.remove(i);
            }
        }



        function saveOrganization(){
            try {
                var organizationId = document.getElementById("organizationId").value;
                var locationId = document.getElementById("locationId").value;
                var userId = document.getElementById("userId").value;


                var url = "<c:url value="./actions/ActionChangeCurrentOrganization.jsp"/>?userId=" + userId + "&organizationId=" + organizationId + "&locationId=" + locationId;
                var ajaxRequest = GetBrowserXMLHttpRequest();
                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState === 4) {
                        var response = ajaxRequest.responseText;
                        response = response.trim();
                        var resultList = response.split('|');
                        if (resultList.length > 1) {
                            var code = resultList[0];
                            if (code === '0') {
                                //update successful, refresh grid
                                parent.closeWindow();
                            } else {
                                //not successful with update, notify user
                                alert(resultList[1]);
                            }
                        }
                    }
                };
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }catch(err){
                alert(err.message);
            }
        }


        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save and Close", "data_disk.gif", null);
            toolbar.setItemToolTip('btnSave', 'Search for a user');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Cancel", "button_close.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Cancel search');
            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnSave') {
                saveOrganization();
            }
            else if (buttonId === 'btnCancel') {
                parent.closeWindow();
            }
        }
    </script>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<form name="form1">
    <input type="hidden" name="userId" id="userId" value="${user.userId}">
    <input type="hidden" name="update" value="true">
    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <table class="controlbox" width="100%">
        <tr>
            <td>
                <FIELDSET>
                    <LEGEND>Organization Details:</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td width="32%" align="right">
                                <label><font size="1" face="Tahoma">User:<em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">

                                <label><font size="1" face="Tahoma">${user.fullName} </font></label>
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label><font size="1" face="Tahoma">Organization:<em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">

                                <label><font size="1" face="Tahoma">${organization.organizationName}</font></label>
                            </td>
                        </tr>

                        <tr>
                            <td width="32%" align="right">
                                <label for="organizationId"><font size="1" face="Tahoma">New:<em><font color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <select class="textfield_effect" id="organizationId" name="organizationId" onchange="loadOrganizationLocations(this.value);">

                                    <sql:setDataSource dataSource="jdbc/ads"/>
                                    <sql:query var="organizationData">
                                        select * from organizations o
                                        where o.active = true
                                        and o.organizationId <> ?
                                        order by organizationName
                                        <sql:param value="${user.organizationId}"/>
                                    </sql:query>
                                    <option value="">Select Organization</option>
                                    <c:forEach items="${organizationData.rows}" var="organization">
                                        <c:set var="selected" value=""/>
                                        <option value="${organization.organizationId}" ${selected}>${organization.organizationName}</option>
                                    </c:forEach>
                                </select>
                            </td>
                        </tr>

                        <tr>
                            <td width="32%" align="right">
                                <label for="locationId"><font size="1" face="Tahoma">Location<em><font color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <select class="textfield_effect"
                                        id="locationId"
                                        name="locationId"
                                        size="1"
                                        tabindex="2">
                                    <option value="-1">-Select Type-</option>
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