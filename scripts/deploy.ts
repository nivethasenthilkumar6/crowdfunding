import { network } from "hardhat";

async function main() {
  // Deploy implementation
  const { ethers } = await network.connect();
  const Campaign = await ethers.getContractFactory(
    "CrowdfundingCampaign"
  );

  const implementation = await Campaign.deploy();
  await implementation.waitForDeployment();

  const implementationAddress = await implementation.getAddress();

  console.log(
    "CrowdfundingCampaign implementation deployed to:",
    implementationAddress
  );

  // Deploy factory
  const Factory = await ethers.getContractFactory(
    "CampaignFactory"
  );

  const factory = await Factory.deploy(
    implementationAddress
  );

  await factory.waitForDeployment();

  const factoryAddress = await factory.getAddress();

  console.log(
    "CampaignFactory deployed to:",
    factoryAddress
  );
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});