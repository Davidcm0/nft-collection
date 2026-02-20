//SPDX-License-Identifier: MIT

pragma solidity 0.8.30;

import "../lib/openzeppelin-contracts/contracts/token/ERC721/ERC721.sol";
import {Strings} from "../lib/openzeppelin-contracts/contracts/utils/Strings.sol";
import "../lib/openzeppelin-contracts/contracts/access/Ownable.sol";

contract NFTCollection is ERC721, Ownable {
    //NOTARIA O REGISTRO DE PROPIEDAD.
    //ESTO SE PUEDE IMPLEMENTAR COMO SI FUESE UNA NOTARIA O REGISTRO DE PROPIEDAD, DONDE CADA TOKENID ES UN DOCUMENTO O PROPIEDAD, Y LA METADATA CONTIENE LA INFORMACION DE ESA PROPIEDAD, COMO EL NOMBRE, DESCRIPCION, IMAGEN, ETC. ASI SE PUEDE TENER UN REGISTRO INALTERABLE DE PROPIEDADES O DOCUMENTOS EN LA CADENA DE BLOQUES.
    using Strings for uint256; //buscarlo en la doc de openzeppelin, es un helper para convertir uint256 a string, entre otras cosas

    uint256 public currentTokenId;//0 by default
    uint256 public  immutable maxSupply;
    uint256 public price = 0.01 ether;
    uint256 public presalePrice = 0.005 ether;
    string public baseURI;
    string public hiddenURI;
    bool public active;
    bool public presaleActive;
    bool public revealed;

    event Minted(address indexed to, uint256 indexed tokenId);
    event PresaleMinted(address indexed to, uint256 indexed tokenId);

    constructor(string memory name_, string memory symbol_, uint256 maxSupply_, string memory baseURI_, string memory hiddenURI_) ERC721(name_, symbol_) Ownable(msg.sender) {
        currentTokenId = 0;
        maxSupply = maxSupply_;
        baseURI = baseURI_;
        hiddenURI = hiddenURI_;
        active = false;
        presaleActive = false;
        revealed = false;
    }

    function totalSupply() external view returns (uint256) {
        return currentTokenId;
    }

    function setBaseURI(string memory baseURI_) external onlyOwner {
        require(!revealed, "Cannot change base URI after reveal");
        baseURI = baseURI_;
    }

    function setHiddenURI(string memory hiddenURI_) external onlyOwner {
        require(!revealed, "Cannot change hidden URI after reveal");
        hiddenURI = hiddenURI_;
    }

    function reveal() external onlyOwner {
        require(!revealed, "Already revealed");
        revealed = true;
    }

    function setActive(bool active_) external onlyOwner {
        active = active_;
    }

    function setPresaleActive(bool presaleActive_) external onlyOwner {
        presaleActive = presaleActive_;
    }

    function setMintPrice(uint256 price_) external onlyOwner {
        price = price_;
    }

    function setPresaleMintPrice(uint256 presalePrice_) external onlyOwner {
        presalePrice = presalePrice_;
    }

    function mint() external payable {
        require(active, "Minting is not active");
        require(msg.value == price, "Incorrect mint price");
        require(currentTokenId < maxSupply, "Sold out");
        _safeMint(msg.sender, currentTokenId);
        currentTokenId++;
        emit Minted(msg.sender, currentTokenId - 1);
    }

    function mintPresale() external payable {
        require(presaleActive, "Presale minting is not active");
        require(msg.value == presalePrice, "Incorrect mint presale price");
        require(currentTokenId < maxSupply, "Sold out");
        _safeMint(msg.sender, currentTokenId);
        currentTokenId++;
        emit PresaleMinted(msg.sender, currentTokenId - 1);
    }

    function withdraw() external onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");
        (bool success, ) = payable(owner()).call{value: balance}("");
        require(success, "Failed to withdraw funds");
    }

    function tokenURI(uint256 tokenId) public override view virtual returns (string memory) {
        _requireOwned(tokenId);

        if(!revealed) {
            return hiddenURI;
        }

        string memory baseURI = _baseURI();
        return bytes(baseURI).length > 0 ? string.concat(baseURI, tokenId.toString(), ".json") : "";
    } // ipfs://bafybeicjcfxxybwcyq7ea7cmqsajvd4bozitgyyukfkbciijznxvorbgri/0.json

    function _baseURI() internal override view virtual returns (string memory) {
        return baseURI;
    }
    
}