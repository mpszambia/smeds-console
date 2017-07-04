<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Module" %>
<%@ page import="com.ads.agropay.persistence.security.views.Role" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="java.util.List" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 20, 2010
  Time: 2:51:18 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head><title>Simple jsp page</title></head>
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dataView/codebase/dhtmlxdataview.css"/>">
<script src="<c:url value="/dhtmlx/dataView/codebase/dhtmlxdataview.js"/>"></script>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("currentUser", currentUser);
    String ribbonCellHeight = request.getParameter("ribbonCellHeight"); //pixels
    pageContext.setAttribute("ribbonCellHeight",ribbonCellHeight);

%>
<script>
    var moduleURLArray,moduleImageArray;

    var dhxDataView;
    var currentColor;
    var newColor;
    var imagePath = '<c:url value="/images/modIcons/"/>';


    function setupDataViewDynamically() {

        moduleURLArray = new Array();
        moduleImageArray = new Array();
        dhxDataView = new dhtmlXDataView({
            container: "data_container",
            type: {
                template: "<br><center><img src='#Image#'><br>#ModuleName#</center>",
                margin: 0,
                padding: 0,
                height: ${ribbonCellHeight},
                width: 110
            },
            tooltip: {
                template: "#Description#"
            }

        });

        <%
         try {
              Role role = null;
              String accessModules = "";
              String module = "";
              if(currentUser!=null){
                  role = currentUser.getCurrentRole();
                   if(role!=null){
                   accessModules = role.getAccessModules();
                   }
                  }
               if(accessModules!=null && accessModules.length()>0 ){
               List<Module> serviceModules = ConsoleApplicationCore.getInstance().getServiceModulesResource().getApplicationModules("admin").getPayload().getValues();

                int counter = 0;
                String homeModule = "0";
                boolean homeModuleDynamic = false;
                String homeModuleUrl = "";
                pageContext.setAttribute("contextPath",request.getContextPath());
                for(Module serviceModule:serviceModules){
                boolean active = serviceModule.isActive();
                if(active){
                     if(serviceModule.getDisplayOrder()==0){//this is the first module we display
                        homeModule = ""+serviceModule.getModuleCode();
                        homeModuleUrl = serviceModule.getModuleUrl();
                        homeModuleDynamic = serviceModule.isDynamic();
                    }
                    //now we see if this user's role is authorized to view this module
                    final String moduleCode = serviceModule.getModuleCode();

                    if(accessModules.contains(moduleCode)){

                    pageContext.setAttribute("icon",serviceModule.getModuleIcon());
                    pageContext.setAttribute("description",serviceModule.getModuleDescription());
                    pageContext.setAttribute("name",serviceModule.getModuleName());
                    pageContext.setAttribute("code",serviceModule.getModuleCode());
                    pageContext.setAttribute("id",serviceModule.getModuleCode());
                    pageContext.setAttribute("url",serviceModule.getModuleUrl());
                    pageContext.setAttribute("dynamic",serviceModule.isDynamic());
                    pageContext.setAttribute("counter",counter);
                    pageContext.setAttribute("applicationName",serviceModule.getApplication());
                    pageContext.setAttribute("homeModule",homeModule);
                    pageContext.setAttribute("homeModuleDynamic",homeModuleDynamic);
                    pageContext.setAttribute("homeModuleUrl",homeModuleUrl);
                    pageContext.setAttribute("counter",counter);


                    %>
        addServiceModule('${id}_${dynamic}', '${icon}', '${name}', '${description}', '${contextPath}${url}');
        <%
                    counter++;
                }
                }
                }
               }
            }
            catch (Exception e) {
                        e.printStackTrace();
            }
        %>


        dhxDataView.attachEvent("onItemClick", onItemClick);
        //now load the home module
        if('${counter}'>0){
            dhxDataView.select('${homeModule}_${homeModuleDynamic}');
        }
        parent.displayApplication('${applicationName}','${homeModule}', '${contextPath}${homeModuleUrl}','${homeModuleDynamic}');

    }

    /**
     *
     * @param moduleId
     * @param image
     * @param moduleName
     * @param description
     * @param targetUrl
     */
    function addServiceModule(moduleId, image, moduleName, description, targetUrl) {
        moduleURLArray[moduleName] = targetUrl;
        moduleImageArray[moduleName] = image;
        dhxDataView.add({
            id: moduleId,
            Image: imagePath + image,
            ModuleName: moduleName,
            Description: description
        });
    }

    /**
     *
     * @param itemId
     * @param ev
     * @param html
     */
    function onItemClick(itemId, ev, html) {

        var moduleName = dhxDataView.get(itemId).ModuleName;
        var moduleUrl = moduleURLArray[moduleName];
        var moduleImage = moduleImageArray[moduleName];
        var dynamic;
        if(itemId.indexOf("true")>0){//true will be at the end of itemId
            dynamic = true;
        }else{
            dynamic = false;
        }
        moduleUrl = moduleUrl +"?moduleImage="+moduleImage;
        //parent here is application.jsp
        parent.displayApplication('${applicationName}',itemId, moduleUrl,dynamic);
    }

    /**
     *
     * @param itemId
     * @param ev
     * @param html
     */
    function onMouseOver(itemId, ev, html) {
        newColor = "#f5f5dc";
        var moduleName = dhxDataView.get(itemId).ModuleName;
        var moduleContainer = document.getElementById(moduleName);
        if (moduleContainer) {
            currentColor = moduleContainer.currentStyle.background;
            moduleContainer.style.background = newColor;
        }
    }

    /**
     *
     * @param itemId
     * @param ev
     * @param html
     */
    function onMouseOut(itemId, ev, html) {
        var moduleName = dhxDataView.get(itemId).ModuleName;
        var moduleContainer = document.getElementById(moduleName);
        if (moduleContainer) {
            moduleContainer.style.background = "transparent";
        }
    }

    function applicationProgressOn() {
        parent.applicationProgressOn();
    }

    function applicationProgressOff() {
        parent.applicationProgressOff();
    }


</script>

<body style="width:100%;height:${ribbonCellHeight}px;overflow:hidden;margin:0;padding:0;">
<div id="data_container"
     style="overflow:hidden; background-color:#e6f5fb;width:100%;height:${ribbonCellHeight}px;margin:0;padding:0;"></div>
<script>
    setupDataViewDynamically();
</script>
</body>
</html>