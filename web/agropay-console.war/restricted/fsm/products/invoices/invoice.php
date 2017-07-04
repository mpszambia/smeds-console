<?php
include_once 'database\ClientDAL.php';
include_once 'database\CoverDAL.php';
include_once 'database\VehicleDAL.php';
include_once 'database\InsurerDAL.php';
include_once 'database\Client.php';
include_once 'database\Cover.php';
include_once 'database\Vehicle.php';
include_once 'database\Insurer.php';
$clientDAL = new ClientDAL();
$covertDAL = new CoverDAL();
$vehicleDAL = new VehicleDAL();
$insurerDAL = new InsurerDAL();
$client = new Client("create","");
$cover = new Cover("create","");
$vehicle = new Vehicle("create","");
$insurer = new Insurer("create","");


//parsed message handling
if (isset ($_GET['coverId'])) {
    $coverId = $_GET['coverId'];
    $organisation = $clientDAL->retrieveClient(1);
    $cover = $covertDAL->retrieveCover($coverId);
    $clientId = $cover->clientId;
    $client = $clientDAL->retrieveClient($clientId);
    $vehicleId = $cover->vehicleId;
    $vehicle = $vehicleDAL->retrieveVehicle($vehicleId);
    $insurerId = $cover->insurerId;
    $insurer = $insurerDAL->retrieveInsurer($insurerId);
}
?>
<html lang="en">
<head>
    <meta charset="utf-8">
    <title>SIB - IMS</title>

    <!-- Bootstrap core CSS     -->
    <link href="assets/css/bootstrap.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="style.css" media="all" />
</head>
<body>
<header class="clearfix">
    <div id="logo">
        <img src="assets/img/sib_transparent_logo.png">
        <div id="company" class="clearfix">
            <div> <?php echo $organisation->displayName ?></div>
            <div> <?php echo $organisation->address ?></div>
            <div> <?php echo $organisation->phoneNumber ?></div>
            <div><?php echo $organisation->email ?></a></div>
        </div>
    </div>


    <h1>BINDER</h1>
    <div id="invoice_no"><h2>No: <?php echo $cover->binderNumber ?></h2></div>

    <h3><?php echo $cover->transactionType ?></h3>
    <div id="project">
        <div><span>INSURER</span> <?php echo $insurer->name ?></div>
        <div><span>BRANCH/DEPT</span> MOTOR</div>
        <?php
        $coverDate = strtotime($cover->creationTime);
        $formattedCoverDate = date("d/m/y", $coverDate);
        ?>
        <div><span>DATE</span> <?php echo $formattedCoverDate ?></div>
        <div><span>PROPOSER NAME</span> <?php echo $client->displayName ?></div>
        <div><span>PROPOSER ADDRESS</span> <?php echo $client->address ?></div>
    </div>
</header>
<main>
    <table class="table table-bordered">
        <tr>
            <th width="30"></th>
            <th><?php echo $cover->coverType ?></th>
            <th>Cover Note: <?php echo $cover->coverNoteNumber ?></th>
        </tr>
        <tr>
            <th>Period of Cover</th>
            <?php
            $coverDateFrom = strtotime($cover->coverDateFrom);
            $coverDateTo = strtotime($cover->coverDateTo);
            $formattedCoverDateFrom = date("d/m/y", $coverDateFrom);
            $formattedCoverDateTo = date("d/m/y", $coverDateTo);
            ?>
            <th colspan="2"><?php echo $formattedCoverDateFrom ?> to <?php echo $formattedCoverDateTo ?></th>
        </tr>
        <tr>
            <th>Interest</th>
            <th colspan="2" style="width: 50%;">Vehicle: <?php echo $vehicle->make ?> <?php echo $vehicle->model ?><br/> Reg No: <?php echo $vehicle->registrationNumber ?> <br/> Chassis No: <?php echo $vehicle->chassisNumber ?> <br/> Eng No: <?php echo $vehicle->engineNumber ?> <br/>Y.O.M: <?php echo $vehicle->yearOfManufacture ?> <br/>Colour: <?php echo $vehicle->colour ?></th>
        </tr>
        <tr>
            <th></th>
            <th colspan="2">Sum Insured: K <?php echo number_format($cover->sumInsured, 2); ?>
                </br> Rate <?php echo $cover->rate ?>%: K <?php echo number_format($cover->sumInsured * $cover->rate / 100,2);?>
                </br> Less 15% NCD: K <?php echo number_format($cover->discount,2) ?>
                </br> PREMIUM: K<?php echo number_format($cover->premium - $cover->discount,2) ?></th>
        </tr>
        <tr>
            <th>Limit Of Liability</th>
            <th colspan="2">K <?php echo number_format($cover->limitOfLiability,2) ?></th>
        </tr>
        <tr>
            <th>Premium Rates</th>
            <th colspan="2"><?php echo $cover->rate ?>%</th>
        </tr>
        <tr>
            <th colspan="2" class="total">BASIC PREMIUM</td>
            <th class="total">K <?php echo number_format($cover->premium - $cover->discount,2) ?></td>
        </tr>
        <tr>
            <th colspan="2" class="grand total">3% LEVY</td>
            <th class="grand total">K <?php echo number_format($cover->vat,2) ?></td>
        </tr>
        <tr>
            <th colspan="2" class="grand total">TOTAL PREMIUM</td>
            <th class="grand total">K <?php echo number_format($cover->premiumDue,2) ?></td>
        </tr>
    </table>


    <div id="notices">

        <table class="table table-bordered">
            <tr>
                <th>Broker Name</th>
                <th></th>
                <th width=400">STAMP</th>
            </tr>
            <tr>
                <th>Broker Signature</th>
                <th></th>

            </tr>
            <tr>
                <th>Prepared By</th>
                <th>Tozyha Phiri</th>

            </tr>
        </table>
    </div>

    <!--<footer>
        This Binder was computer generated and is valid without the signature and seal.
    </footer>-->
</body>
</html>