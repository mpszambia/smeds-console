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
        var myLayout,contactForm,toolbar, organizationsCombo,locationsCombo;

        function doOnLoad() {
            myLayout = new dhtmlXLayoutObject({
                parent: document.body,  // parent container
                pattern: "1C",           // layout's pattern
                skin: "dhx_skyblue"     // optional, layout's skin
            });

            myLayout.cells("a").hideHeader();
            toolbar = myLayout.cells("a").attachToolbar();
            setupToolBar(toolbar);

            contactForm = myLayout.cells("a").attachForm();
            contactForm.loadStruct('<c:url value="data/generateUserCreationForm.jsp"/>',doOnUserFormGenerated);
            contactForm.setSkin("dhx_skyblue");

        }

        function doOnUnload() {
            contactForm.unload();
            contactForm = null;
            parent.closeUserCreationWindow();
        }

        function doOnUserFormGenerated(){
            organizationsCombo = contactForm.getCombo("organizations");
            organizationsCombo.attachEvent("onChange", organizationSelected);
            contactForm.attachEvent("onChange", addModuleAccess);

        }

        function organizationSelected(){
            var organizationId = organizationsCombo.getSelectedValue();
            var organizationName = organizationsCombo.getSelectedText();
            loadOrganizationLocations(organizationId,organizationName);
        }

        function loadOrganizationLocations(organizationId,organizationName) {
            locationsCombo = contactForm.getCombo("locations");
            if (locationsCombo != null) {
                locationsCombo.clearAll();
                locationsCombo.load("data/getOrganizationLocations.jsp?organizationId=" + organizationId);
            }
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
            }
        }

    </script>
</head>
<body onload="doOnLoad();">

</body>
</html>