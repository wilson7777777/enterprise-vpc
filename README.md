Enterprise AWS VPC Infrastructure as Code

A professional-grade AWS network deployment using Terraform. This project automates the creation of a secure, 3-tier-ready VPC and launches a live web server with a custom Bootstrap frontend.



🚀 Features

Custom VPC: Isolated network with public and private subnets.



Remote State Management: Infrastructure state is stored securely in AWS S3 with DynamoDB state locking.



Security: Configured Security Groups to allow HTTP traffic (Port 80) while restricting other access.



Automated Web Server: EC2 instance deployment with automated software installation via user\_data.



🛠️ Technology Stack

Cloud Provider: AWS



IaC Tool: Terraform



Scripting: Bash



Version Control: Git \& GitHub



📂 Project Structure

main.tf: Contains the VPC, Subnets, Gateway, Security Group, and EC2 definitions.



.gitignore: Ensures sensitive Terraform files are not pushed to version control.

