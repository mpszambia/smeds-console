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
        var pageLayout,permissionsForm,toolbar, organizationsCombo,locationsCombo;

        function doOnLoad() {
            pageLayout = new dhtmlXLayoutObject({
                parent: document.body,  // parent container
                pattern: "1C",           // layout's pattern
                skin: "dhx_skyblue"     // optional, layout's skin
            });

            pageLayout.cells("a").hideHeader();
            permissionsForm = pageLayout.cells("a").attachForm();
            permissionsForm.loadStruct('<c:url value="data/generateUserPermissionsForm.jsp"/>',doOnPermissionFormGenerated);
            permissionsForm.setSkin("dhx_skyblue");

        }

        function doOnUnload() {
            permissionsForm.unload();
            permissionsForm = null;
        }

        function doOnPermissionFormGenerated(){
            permissionsForm.attachEvent("onChange", addModuleAccess);
        }

        function addModuleAccess(value,state){
            alert(value);
        }

        function addApplicationAccess(value,state){

        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save", "save.png", null);
            toolbar.setItemToolTip('btnSave', 'Save user');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Close", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Close');
            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnSave') {

            }else if (buttonId === 'btnCancel') {
                doOnUnload();
                parent.close();
            }
        }

    </script>
</head>
<body onload="doOnLoad();">
</body>
</html>