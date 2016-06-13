<%@ page import="com.ads.bridgeflow.core.reports.domain.ReportResult" %>
<%@ page import="com.ads.bridgeflow.core.reports.domain.ReportRow" %>
<%@ page import="com.ads.bridgeflow.core.reports.domain.RowCell" %>
<%@ page import="com.ads.rda.bridgeflow.console.ConsoleApplicationCore" %>
<%@ page import="com.ads.rda.bridgeflow.persistence.artefacts.serialization.DateArrayTransformer" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Calendar" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    String selectedDate = request.getParameter("selectedDate");

    selectedDate = "2014-05-15";
    Date date = null;
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
    if (selectedDate != null) {
        try {
            date = sdf.parse(selectedDate);
            date = new Date();
        } catch (Throwable e) {
            date = new Date();
        }
    } else {
        date = new Date();
    }
    Integer[] dateArray = DateArrayTransformer.fromDate(date, false);
    selectedDate = DateArrayTransformer.toJSONString(dateArray, false);
    ReportResult reportResult = ConsoleApplicationCore.getInstance().generateWeighStationDailyReport(selectedDate, Calendar.MONTH);
    sdf = new SimpleDateFormat("dd/MM/yyyy");
    String dateValue = sdf.format(date);
    List<RowCell> rowCells = null;
    List<ReportRow> reportRows = reportResult.getReportRows();
    List<RowCell> columns = new ArrayList<RowCell>();
    System.out.println("reportRows.size() = " + reportRows.size());
    for (ReportRow reportRow : reportRows) {
        rowCells = reportRow.getRowCells();
        for (RowCell rowCell : rowCells) {
            columns.add(rowCell);
        }
        break;
    }

%>
