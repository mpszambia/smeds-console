<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Module" %>
<%@ page import="com.ads.agropay.persistence.security.views.ModuleApplication" %>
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


<body onload="setupDataViewDynamically();" style="width:100%;height:${ribbonCellHeight}px;overflow:hidden;margin:0;padding:0;">
<div id="data_container"
     style="overflow:hidden; background-color:#e6f5fb;width:100%;height:${ribbonCellHeight}px;margin:0;padding:0;"></div>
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

               String accessModules = "";
               accessModules = currentUser.getModuleApplicationCodes(Module.ISM_CODE);
               if(accessModules!=null && accessModules.length()>0 ){
               Module module = ConsoleApplicationCore.getInstance().getServiceModulesResource().getModuleWithApplications(Module.ISM_CODE).getPayload();
               List<ModuleApplication> moduleApplications = module.getModuleApplications();
                int counter = 0;
                String homeModule = "0";
                boolean homeModuleDynamic = false;
                String homeModuleUrl = "";
                pageContext.setAttribute("contextPath",request.getContextPath());
                for(ModuleApplication moduleApplication:moduleApplications){
                if(moduleApplication.isActive()){
                     if(moduleApplication.getDisplayOrder()==0){//thi is the first module we display
                        homeModule = ""+moduleApplication.getCode();
                        homeModuleUrl = moduleApplication.getUrl();
                        homeModuleDynamic = moduleApplication.isDynamic();
                    }

                    //now we see if this user's role is authorized to view this module
                    if(accessModules.contains(moduleApplication.getCode())){

                    pageContext.setAttribute("icon",moduleApplication.getIcon());
                    pageContext.setAttribute("description",moduleApplication.getDescription());
                    pageContext.setAttribute("name",moduleApplication.getName());
                    pageContext.setAttribute("code",moduleApplication.getCode());
                    pageContext.setAttribute("id",moduleApplication.getCode());
                    pageContext.setAttribute("url",moduleApplication.getUrl());
                    pageContext.setAttribute("dynamic",moduleApplication.isDynamic());
                    pageContext.setAttribute("counter",counter);
                    pageContext.setAttribute("moduleCode",module.getCode());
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
        setActiveISMApplicationModule();

    }

    /**
     *
     * @param moduleId
     * @param image
     * @param moduleCode
     * @param description
     * @param targetUrl
     */
    function addServiceModule(moduleId, image, moduleCode, description, targetUrl) {
        moduleURLArray[moduleCode] = targetUrl;
        moduleImageArray[moduleCode] = image;
        dhxDataView.add({
            id: moduleId,
            Image: imagePath + image,
            ModuleName: moduleCode,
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
        var moduleCode = dhxDataView.get(itemId).ModuleName;
        var moduleUrl = moduleURLArray[moduleCode];
        var moduleIcon = moduleImageArray[moduleCode];
        var dynamic;
        if(itemId.indexOf("true")>0){//true will be at the end of itemId
            dynamic = true;
        }else{
            dynamic = false;
        }
        moduleUrl = moduleUrl +"?moduleIcon="+moduleIcon;
        parent.displayApplication('${moduleCode}',itemId, moduleUrl,dynamic);

    }

    /**
     *
     * @param itemId
     * @param ev
     * @param html
     */
    function onMouseOver(itemId, ev, html) {
        newColor = "#f5f5dc";
        var moduleCode = dhxDataView.get(itemId).ModuleName;

        var moduleContainer = document.getElementById(moduleCode);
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
        var moduleCode = dhxDataView.get(itemId).ModuleName;
        var moduleContainer = document.getElementById(moduleCode);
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

    function setISMApplicationModuleCookie(moduleId) {
        alert('setISMApplicationModuleCookie = '+moduleId);
        document.cookie = 'LastViewedISMApplicationModule=' + moduleId + '; expires=${cookieExpiry}; path=/';
        return true;
    }

    function setActiveISMApplicationModule() {
        var moduleCode;
        var homeModule;
        var homeModuleUrl;
        var homeModuleDynamic;
        var lastViewedItem = '${cookie.LastViewedISMApplicationModule.value}';
        if(lastViewedItem){

        }else{
             if('${counter}'>0){
                    dhxDataView.select('${homeModule}_${homeModuleDynamic}');
                }
        }
        parent.displayApplication('${moduleCode}','${homeModule}', '${contextPath}${homeModuleUrl}','${homeModuleDynamic}');
        return true;
    }


</script>
</body>
</html>