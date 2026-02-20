//SPDX-License-Identifier: MIT

pragma solidity 0.8.30;

import {Script} from "forge-std/Script.sol";
import {NFTCollection} from "../src/NFTCollection.sol";

contract DeployNFTCollection is Script {
    function run() external returns (NFTCollection) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);
        string memory name = "My first NFT Collection - David";
        string memory symbol = "GND";
        uint256 maxSupply = 2;
        string memory baseURI = "ipfs://bafybeicjcfxxybwcyq7ea7cmqsajvd4bozitgyyukfkbciijznxvorbgri/";
        string memory hiddenURI = "ipfs://bafybeic247k22radfj7iqzkbfv7rect4gxrfgjz4rqg4im7epkezmtsifq";

        NFTCollection nftCollection = new NFTCollection(name, symbol, maxSupply, baseURI, hiddenURI);
        vm.stopBroadcast();
        return nftCollection;
    }
}