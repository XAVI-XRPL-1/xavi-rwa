const hre = require("hardhat");

async function main() {
  console.log("Deploying RWA Launchpad to XRPL EVM Sidechain...\n");

  const [deployer] = await hre.ethers.getSigners();
  console.log("Deployer:", deployer.address);
  
  const balance = await hre.ethers.provider.getBalance(deployer.address);
  console.log("Balance:", hre.ethers.formatEther(balance), "XRP\n");

  const RWALaunchpad = await hre.ethers.getContractFactory("RWALaunchpad");
  const launchpad = await RWALaunchpad.deploy();
  await launchpad.waitForDeployment();

  const address = await launchpad.getAddress();
  console.log("✅ RWALaunchpad deployed to:", address);
  console.log("\nExplorer:", `https://explorer.xrplevm.org/address/${address}`);
  
  console.log("\nContract Settings:");
  console.log("- Launch Fee:", hre.ethers.formatEther(await launchpad.launchFee()), "XRP");
  
  console.log("\n📝 RWAToken contract is deployed as a factory template.");
  console.log("Each launched token will be a new RWAToken instance.");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
