// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/// @title ChainPoll — Decentralized Poll & Survey System
/// @authors Muhammad Ahmed (22i-7441), Irsam Maan (22i-7435), Laila Tariq (22i-1574)

contract ChainPoll {

    // ─────────────────────────────────────────────
    //  Data Structures
    // ─────────────────────────────────────────────

    struct Poll {
        uint256 id;
        address creator;
        string  question;
        string[] options;
        uint256[] voteCounts;
        mapping(address => bool)    hasVoted;
        mapping(address => uint256) voterChoice;   // stores which option they picked
        uint256 deadline;   // Unix timestamp
        bool    active;
    }

    // ─────────────────────────────────────────────
    //  State
    // ─────────────────────────────────────────────

    uint256 private _nextPollId;
    mapping(uint256 => Poll) private _polls;

    // ─────────────────────────────────────────────
    //  Events
    // ─────────────────────────────────────────────

    event PollCreated(
        uint256 indexed pollId,
        address indexed creator,
        string  question,
        uint256 deadline
    );

    event VoteCast(
        uint256 indexed pollId,
        address indexed voter,
        uint256 optionIndex
    );

    event PollClosed(
        uint256 indexed pollId,
        address indexed creator
    );

    // ─────────────────────────────────────────────
    //  Core Functions
    // ─────────────────────────────────────────────

    /**
     * @notice Create a new poll.
     * @param question        The poll question text.
     * @param options         Array of answer option strings (2–10 options).
     * @param durationSeconds How many seconds from now until voting closes.
     * @return pollId         The ID of the newly created poll.
     */
    function createPoll(
        string calldata question,
        string[] calldata options,
        uint256 durationSeconds
    ) external returns (uint256 pollId) {
        require(bytes(question).length > 0,  "Question cannot be empty");
        require(options.length >= 2,         "Need at least 2 options");
        require(options.length <= 10,        "Maximum 10 options allowed");
        require(durationSeconds > 0,         "Duration must be positive");

        pollId = _nextPollId++;

        Poll storage p = _polls[pollId];
        p.id       = pollId;
        p.creator  = msg.sender;
        p.question = question;
        p.deadline = block.timestamp + durationSeconds;
        p.active   = true;

        for (uint256 i = 0; i < options.length; i++) {
            require(bytes(options[i]).length > 0, "Option text cannot be empty");
            p.options.push(options[i]);
            p.voteCounts.push(0);
        }

        emit PollCreated(pollId, msg.sender, question, p.deadline);
    }

    /**
     * @notice Cast a vote on an active poll.
     * @param pollId      The ID of the poll.
     * @param optionIndex Zero-based index of the chosen option.
     */
    function vote(uint256 pollId, uint256 optionIndex) external {
        Poll storage p = _polls[pollId];

        require(p.active,                               "Poll is closed");
        require(block.timestamp <= p.deadline,          "Poll deadline has passed");
        require(!p.hasVoted[msg.sender],                "You have already voted");
        require(optionIndex < p.options.length,         "Invalid option index");

        p.hasVoted[msg.sender]    = true;
        p.voterChoice[msg.sender] = optionIndex;
        p.voteCounts[optionIndex]++;

        emit VoteCast(pollId, msg.sender, optionIndex);
    }

    /**
     * @notice Get the full results of a poll.
     * @param pollId The ID of the poll.
     * @return question    The poll question.
     * @return options     Array of option strings.
     * @return voteCounts  Parallel array of vote tallies.
     * @return deadline    Unix timestamp when poll closes.
     * @return active      Whether the poll is still open.
     * @return creator     Address of the poll creator.
     */
    function getResults(uint256 pollId)
        external
        view
        returns (
            string memory question,
            string[] memory options,
            uint256[] memory voteCounts,
            uint256 deadline,
            bool active,
            address creator
        )
    {
        Poll storage p = _polls[pollId];
        require(p.deadline > 0, "Poll does not exist");

        question   = p.question;
        options    = p.options;
        voteCounts = p.voteCounts;
        deadline   = p.deadline;
        active     = p.active && (block.timestamp <= p.deadline);
        creator    = p.creator;
    }

    /**
     * @notice Check whether a specific address has voted on a poll,
     *         and which option they chose.
     * @return hasVoted   True if they have already voted.
     * @return choice     The option index they voted for (0 if not voted).
     */
    function getVoterInfo(uint256 pollId, address voter)
        external
        view
        returns (bool hasVoted, uint256 choice)
    {
        Poll storage p = _polls[pollId];
        hasVoted = p.hasVoted[voter];
        choice   = p.voterChoice[voter];
    }

    /**
     * @notice Close a poll before its natural deadline.
     *         Only callable by the poll creator.
     * @param pollId The ID of the poll to close.
     */
    function closePoll(uint256 pollId) external {
        Poll storage p = _polls[pollId];
        require(p.creator == msg.sender, "Only creator can close this poll");
        require(p.active,                "Poll is already closed");

        p.active = false;
        emit PollClosed(pollId, msg.sender);
    }

    /**
     * @notice Get the total number of polls ever created.
     */
    function getTotalPolls() external view returns (uint256) {
        return _nextPollId;
    }
}
