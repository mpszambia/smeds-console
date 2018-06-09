<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Module" %>
<%@ page import="java.util.List" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<%
    List<Module> modules = ConsoleApplicationCore.getInstance().getServiceModulesResource().getAllModules().getPayload().getValues();
    session.setAttribute("modules",modules);

%>
<head>
    <link rel=stylesheet href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.css"/>" type="text/css">
    <link rel=stylesheet href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/skins/material/dhtmlx.css"/>" type="text/css">
    <link rel=stylesheet href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/skins/skyblue/dhtmlx.css"/>" type="text/css">
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script language="javascript" src="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.js"/>"></script>
    <style>
        /* it's important to set width/height to 100% for full-screen init */
        html, body {
            width: 100%;
            height: 100%;
            margin: 0px;
            overflow: hidden;
        }
    </style>
    <script>
        var pageLayout,rolesForm;

        function doOnLoad() {
            pageLayout = new dhtmlXLayoutObject({
                parent: document.body,  // parent container
                pattern: "1C",           // layout's pattern
                skin: "dhx_skyblue"     // optional, layout's skin
            });

            pageLayout.cells("a").hideHeader();
            rolesForm = pageLayout.cells("a").attachForm();
            rolesForm.loadStruct('<c:url value="data/generateRoleAssignmentForm.jsp"/>',doOnPermissionFormGenerated);
            rolesForm.setSkin("dhx_skyblue");

        }

        function doOnUnload() {
            rolesForm.unload();
            rolesForm = null;
        }

        function doOnPermissionFormGenerated(){
            rolesForm.attachEvent("onChange", updateUserRole);
        }

        function updateUserRole(fieldName, value, state){
            if(fieldName.indexOf('role') !== -1 && state) {
                var url = "<c:url value="./actions/actionUpdateUserRole.jsp"/>?roleId=" + value + "&state=" + state;
                var ajaxRequest = GetBrowserXMLHttpRequest();
                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState === 4) {
                        var response = ajaxRequest.responseText;
                        response = response.trimAll();
                        var resultList = response.split('|');
                        if (resultList.length > 1) {
                            var code = resultList[0];
                            if (code === 0) {
                                //update successful, refresh grid
                            } else {
                                //not successful with update, notify user
                                alert('Role change not successful');
                            }
                        }
                    }
                };
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }
        }


    </script>
</head>
<body onload="doOnLoad();">
</body>
</html>