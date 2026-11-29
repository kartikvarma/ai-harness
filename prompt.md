I'm trying to create an AI Harness using skills, tools and agents to setup a workflow that will work with both large project or multi repo workspace.

## Harness Responsibilties

### Basic Rules
* The harness should help with new feature development,bug fixes or starting completely new repo.
* The harness should start by exploring the idea or the bug and should be able find a way for the problem and then plan the architecture and design a solution.
* For here either create jira/linear like ticket, gh issues or just plan task.md files.  
* Then move on the implementation.

### Implementation Stategy
* The impelementation should be be vertically sliced.

#### Single Project
* If it was single project then vertical slicing should be just in the project.

#### Workspace
* If its workspace the split should across different repos. 


### Changes
* Always maintains a changes directory in the project or multiple changes directories if working in a workspace environment, one in the Workspace and one in each repo.
* The changes should be documented in a change.yml file inside the feature directory with the tasks and status 

### Flow
The flow of implementation should be as follows

* Ask how each task or split should be implemented? Should each task be a testable commit and PR or can we merge multiple tasks into one PR.
* Start with interface or the api and create tests for these interface
* Implement one interface at a time. 
* None of the changes should break the build or break the flow.
* Try to keep the commits smaller and reviewable by a human. Typically 5 - 6 files if not ask when in doubt.
* Every change should have tests where applicable. 
* Follow the project level agent files to understand more about the tools needed to write the tests.

### Review
* Review the code to make sure the business criteria is achieved.
* Ensure the OWSAP Top 10 Web security and API security.
* Ensure the documentation is thorough.

