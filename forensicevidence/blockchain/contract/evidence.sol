// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract EvidenceContract {

    struct Evidence {
        uint256 crimeId;
        uint256 staffId;
        string staffName;
        string description;
        string collectedDate;
        string verified;
        string ipfsHash;   // CID from IPFS
    }

    Evidence[] private evidences;

    event EvidenceAdded(
        uint256 indexed evidenceId,
        uint256 crimeId,
        string ipfsHash
    );

    function addEvidence(
        uint256 _crimeId,
        uint256 _staffId,
        string memory _staffName,
        string memory _description,
        string memory _collectedDate,
        string memory _verified,
        string memory _ipfsHash
    ) public {

        evidences.push(
            Evidence(
                _crimeId,
                _staffId,
                _staffName,
                _description,
                _collectedDate,
                _verified,
                _ipfsHash
            )
        );

        emit EvidenceAdded(
            evidences.length - 1,
            _crimeId,
            _ipfsHash
        );
    }

    function getEvidence(uint256 index)
        public
        view
        returns (
            uint256,
            uint256,
            string memory,
            string memory,
            string memory,
            string memory,
            string memory
        )
    {
        require(index < evidences.length, "Invalid index");

        Evidence memory e = evidences[index];

        return (
            e.crimeId,
            e.staffId,
            e.staffName,
            e.description,
            e.collectedDate,
            e.verified,
            e.ipfsHash
        );
    }

    function getEvidenceCount() public view returns (uint256) {
        return evidences.length;
    }
}
