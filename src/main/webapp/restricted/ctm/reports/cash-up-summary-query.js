var df = new Packages.java.text.SimpleDateFormat("yyyy-MM-dd");
var df2 = new Packages.java.text.SimpleDateFormat("yyyy-MM-dd");
var startDate = df.parse(params["RP_startDate"].value);
var endDate = df2.parse(params["RP_endDate"].value);
var locationId = params["RP_locationId"].value;


var allBranches = this.queryText;

var specificBranch = "select CURDATE() as Today,locationName as Location, sum(adjustmentAmount) as 'Cash-In'" +
    " from locations l, transfers_vault tv, transfers tr " +
    " where active = true " +
    " and adjustmentType = 'CR' " +
    " and tv.transactionReference <> 'TRANSFER-IN' " +
    " and l.locationId = tv.locationId " +
    " and tv.transactionReference = tr.transferNumber " +
    " and tr.reversal = false " +
    " and DATE(tv.transactionTime) between '" + startDate + "' and '" + endDate + "'" +
    " and tv.locationId = " + locationId +
    " group by locationName ";


if (locationId == '0') {
    this.queryText = allBranches;
} else {
    this.queryText = specificBranch;
}





