<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.AgroDealer" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="java.util.List" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="mps-util" uri="mps-util" %>
<mps-util:noCache/>
<%

    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    // define variables from incoming columnValuesArray
    String posStart = "";
    if (request.getParameter("posStart") != null) {
        posStart = request.getParameter("posStart");
    } else {
        posStart = "0";
    }

    String count = "";
    if (request.getParameter("count") != null) {
        count = request.getParameter("count");
    } else {
        count = "500";
    }

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("currentUser", currentUser);

    String constraints = "";
    String orderBy = "";
    boolean isSet = false;

    Boolean searching = Boolean.parseBoolean(request.getParameter("searching"));
    String searchValue = request.getParameter("searchValue");
    searchValue = (searchValue == null) ? "" : searchValue;
    String organizationType = OrganizationType.AGRO_DEALER.getType();
    List<AgroDealer> agroDealers = null;
    if (searching) {
            agroDealers = ConsoleApplicationCore.getInstance().getAgroDealerResource().getAgroDealersWithNameLike(searchValue).getPayload().getValues();
    }else{
        agroDealers = ConsoleApplicationCore.getInstance().getAgroDealerResource().getAllAgroDealers().getPayload().getValues();
    }

    try {
        orderBy = " ORDER BY locationName ";
        constraints += orderBy;

        String town = "";
        long organizationId;
        String districtName,dealerName;
        String img = null;
        String isActive;
        String type = null;
        int numbers = 1;
        String contextPath = application.getContextPath();
        Location headOffice = null;
        out.write("<rows>");
        for (AgroDealer agroDealer : agroDealers) {
            organizationId = agroDealer.getOrganizationId();
            dealerName = agroDealer.getOrganizationName();
            headOffice  = agroDealer.getHeadOffice();
            if(headOffice!=null) {
                districtName = headOffice.getDistrictName();
                town = headOffice.getTownName();
            }else{
                districtName = "Unknown";
                town = "Unknown";
            }

            type = agroDealer.getOrganizationType().getName();
            if (agroDealer.getActive()) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            isActive = agroDealer.getActive()?"Active":"Inactive";
            out.println("<row id='" + organizationId + "'>");
            out.println("<cell>");
            out.println(numbers);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dealerName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(districtName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(town);
            out.println("</cell>");
            out.println("</row>");
            numbers++;
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    }


%>
