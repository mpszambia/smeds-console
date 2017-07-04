<%@ page import="com.ads.rda.bridgeflow.console.ConsoleApplicationCore" %>
<%@ page import=" com.ads.rda.bridgeflow.persistence.artefacts.dto.VehicleControl" %>
<%@ page import=" com.ads.rda.bridgeflow.persistence.artefacts.serialization.DateArrayTransformer" %>
<%@ page import="com.mps.util.strings.StringEscaper" %>
<%@ page import="java.text.ParseException" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.util.List" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 16, 2010
  Time: 10:52:25 AM
  To change this template use File | Settings | File Templates.
--%>
<%

    String startDateValue = request.getParameter("startDate");
    String endDateValue = request.getParameter("endDate");

    System.out.println("startDateValue = " + startDateValue);
    System.out.println("endDateValue = " + endDateValue);

    String selectedDateField = request.getParameter("selectedField");
    SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
    Integer targetField = Integer.valueOf(selectedDateField);

    Date startDate, endDate = null;
    try {
        startDate = dateFormat.parse(startDateValue);
        endDate = dateFormat.parse(endDateValue);

        Integer[] startDateArray = DateArrayTransformer.fromDate(startDate, false);
        Integer[] endDateArray = DateArrayTransformer.fromDate(endDate, false);
        startDateValue = DateArrayTransformer.toJSONString(startDateArray, false);
        endDateValue = DateArrayTransformer.toJSONString(endDateArray, false);
        int totalCount = 0;
        int posStart = 0;
        String contextPath = application.getContextPath();
        List<VehicleControl> list = new ArrayList<VehicleControl>();
        list = ConsoleApplicationCore.getInstance().findVehicleControlsForPeriod(startDateValue, endDateValue, targetField);
        totalCount = list.size();
        String img, vehicleReg, controlNumber, destinationPlace, originationPlace, status, formattedDate, violation = null;
        boolean inViolation = false;
        dateFormat = new SimpleDateFormat("dd/MM/yyyy, HH:mm");

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        for (VehicleControl vehicleControl : list) {
            if (vehicleControl.getValid()) {
                vehicleReg = vehicleControl.getVehicleRegistration();
                controlNumber = vehicleControl.getControlNumber();
                destinationPlace = vehicleControl.getDestinationPlace();
                originationPlace = vehicleControl.getOriginationPlace();
                formattedDate = dateFormat.format(DateArrayTransformer.toDate(vehicleControl.getTimeOfCreation(), false));
                boolean open = vehicleControl.getOpen();
                inViolation = vehicleControl.getViolation();
                status = open ? "Open" : "Closed";
                violation = inViolation ? "Yes" : "No";

                out.println("<row id='" + controlNumber + "'>");

                if (vehicleReg == null || vehicleReg.length() < 1) {
                    vehicleReg = "-";
                }
                if (controlNumber == null || controlNumber.length() < 1) {
                    controlNumber = "-";
                }
                if (destinationPlace == null || destinationPlace.length() < 1) {
                    destinationPlace = "-";
                }
                if (originationPlace == null || originationPlace.length() < 1) {
                    originationPlace = "-";
                }
                if (formattedDate == null || formattedDate.length() < 1) {
                    formattedDate = "-";
                }

                if (open) {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                } else {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                }

                out.println("<cell>");
                out.println(img);
                out.println("</cell>");
                out.println("<cell>");
                out.println(StringEscaper.escapeXMLForMozilla(controlNumber));
                out.println("</cell>");
                out.println("<cell>");
                out.println(StringEscaper.escapeXMLForMozilla(vehicleReg));
                out.println("</cell>");
                out.println("<cell>");
                out.println(StringEscaper.escapeXMLForMozilla(formattedDate));
                out.println("</cell>");
                out.println("<cell>");
                out.println(StringEscaper.escapeXMLForMozilla(violation));
                out.println("</cell>");
                out.println("<cell>");
                out.println(StringEscaper.escapeXMLForMozilla(status));
                out.println("</cell>");

                out.println("</row>");
            }
        }
        out.write("</rows>");
    } catch (ParseException e) {
        e.printStackTrace();
    }

%>