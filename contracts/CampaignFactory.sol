// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract CampaignFactory {

    address public implementation;
    address[] public campaigns;

    event CampaignCreated(address campaign, address owner);

    constructor(address _implementation) {
        implementation = _implementation;
    }

    function createCampaign(
        uint256 goal,
        uint256 deadline
    ) external returns (address) {

        bytes memory data = abi.encodeWithSignature(
            "initialize(uint256,uint256,address)",
            goal,
            deadline,
            msg.sender
        );

        ERC1967Proxy proxy = new ERC1967Proxy(
            implementation,
            data
        );

        campaigns.push(address(proxy));

        emit CampaignCreated(address(proxy), msg.sender);

        return address(proxy);
    }

    function getAllCampaigns()
        external
        view
        returns (address[] memory)
    {
        return campaigns;
    }
}