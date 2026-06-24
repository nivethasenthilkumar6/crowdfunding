// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

contract CrowdfundingCampaign is
    Initializable,
    UUPSUpgradeable,
    OwnableUpgradeable
{
    uint256 public goal;
    uint256 public deadline;
    uint256 public totalRaised;

    mapping(address => uint256) public contributions;

    event Contributed(address indexed contributor, uint256 amount);
    event Refunded(address indexed contributor, uint256 amount);
    event FundsWithdrawn(address indexed owner, uint256 amount);

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    function initialize(
        uint256 _goal,
        uint256 _deadline,
        address _owner
    ) public initializer {
        __Ownable_init(_owner);

        goal = _goal;
        deadline = _deadline;
    }

    function contribute() external payable {
        require(block.timestamp < deadline, "Campaign ended");
        require(msg.value > 0, "Send ETH");

        contributions[msg.sender] += msg.value;
        totalRaised += msg.value;

        emit Contributed(msg.sender, msg.value);
    }

    function withdrawFunds() external onlyOwner {
        require(block.timestamp >= deadline, "Campaign active");
        require(totalRaised >= goal, "Goal not reached");

        uint256 balance = address(this).balance;

        payable(owner()).transfer(balance);

        emit FundsWithdrawn(owner(), balance);
    }

    function refund() external {
        require(block.timestamp >= deadline, "Campaign active");
        require(totalRaised < goal, "Goal reached");

        uint256 amount = contributions[msg.sender];
        require(amount > 0, "Nothing to refund");

        contributions[msg.sender] = 0;

        payable(msg.sender).transfer(amount);

        emit Refunded(msg.sender, amount);
    }

    function _authorizeUpgrade(address newImplementation)
        internal
        override
        onlyOwner
    {}
}