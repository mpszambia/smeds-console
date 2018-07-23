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
<%@ page import="com.ads.agropay.persistence.views.BaseView" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="java.util.List" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="mps-util" uri="mps-util" %>
<mps-util:noCache/>
<%

    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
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
    String organizationType = request.getParameter("organizationType");
    List<Organization> organizations = null;
    if (searching) {
        if (organizationType.equalsIgnoreCase("0")) {
            organizations = ConsoleApplicationCore.getInstance().getOrganizationResource().getAllOrganizations().getPayload().getValues();
        } else {
            organizations = ConsoleApplicationCore.getInstance().getOrganizationResource().getAllOrganizationsOfType(organizationType).getPayload().getValues();
        }
    } else {
        organizations = ConsoleApplicationCore.getInstance().getOrganizationResource().getAllOrganizations().getPayload().getValues();
    }

    try {
        orderBy = " ORDER BY organizationType ASC ";
        constraints += orderBy;

        String town = "";
        long locationId;
        String locationName;
        String img = null;
        String isActive;
        OrganizationType type = OrganizationType.UNKNOWN;
        int numbers = 1;
        String contextPath = application.getContextPath();
        Location headOffice = null;
        String townName = null;
        out.write("<rows>");
        for (Organization organization : organizations) {
            locationId = organization.getOrganizationId();
            headOffice = organization.getHeadOffice();
            if (headOffice != null) {
                townName = headOffice.getTownName();
                if (townName == null) {
                    townName = BaseView.UNASSIGNED_VALUE;
                }
            }
            locationName = organization.getOrganizationName();
            type = organization.getOrganizationType();
            if (organization.getBankAccount().getBankClientId() < 1) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            }

            isActive = organization.getActive() ? "Active" : "Inactive";
            out.println("<row id='" + locationId + "'>");
            out.println("<cell>");
            out.println(numbers);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(type == null ? OrganizationType.UNKNOWN.getName() : type.getName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(townName);
            out.println("</cell>");
            out.println("</row>");
            numbers++;
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    }


%>
