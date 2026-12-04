
pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    parameters {
        choice(
            name: 'ACTION',
            choices: ['PLAN', 'APPLY', 'DESTROY'],
            description: 'Choose Terraform operation'
        )
    }

    environment {
        AWS_DEFAULT_REGION = 'ap-southeast-2'

        TF_VAR_jenkins_vpc_id = 'vpc-0af8a25e9cd186c09'
        TF_VAR_jenkins_vpc_cidr = '172.31.0.0/16'
        TF_VAR_jenkins_route_table_id = 'rtb-02b2d494f70e566bf'
        TF_VAR_jenkins_security_group_id = 'sg-0b3faa0ddf7d5e769'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Verify AWS Identity') {
            steps {
                sh '''
                    set -e

                    echo "=================================="
                    echo "       AWS IDENTITY CHECK"
                    echo "=================================="

                    aws sts get-caller-identity \
                        --query '{Account:Account,Arn:Arn}' \
                        --output table

                    echo "AWS Region: $AWS_DEFAULT_REGION"
                    echo "EC2 Instance Type: $TF_VAR_instance_type"
                '''
            }
        }

        stage('Terraform Init') {
            steps {
                sh '''
                    terraform init -input=false -reconfigure \
                        -backend-config="bucket=java-microservice-terraform-state-828874705664" \
                        -backend-config="key=kubeadm-ec2/dev/terraform.tfstate" \
                        -backend-config="region=ap-southeast-2" \
                        -backend-config="encrypt=true" \
                        -backend-config="use_lockfile=true"
                '''
            }
        }

        stage('Terraform Format') {
            steps {
                sh 'terraform fmt -check -recursive'
            }
        }

        stage('Terraform Validate') {
            steps {
                sh 'terraform validate'
            }
        }

        stage('Terraform Plan') {
            steps {
                script {
                    if (params.ACTION == 'DESTROY') {
                        sh '''
                            terraform plan \
                                -destroy \
                                -input=false \
                                -out=tfplan
                        '''
                    } else {
                        sh '''
                            terraform plan \
                                -input=false \
                                -out=tfplan
                        '''
                    }
                }
            }
        }

        stage('Review Terraform Plan') {
            steps {
                sh 'terraform show -no-color tfplan'
            }
        }

        stage('Terraform Apply') {
            when {
                expression {
                    params.ACTION == 'APPLY' ||
                    params.ACTION == 'DESTROY'
                }
            }
            steps {
                sh 'terraform apply -input=false tfplan'
            }
        }

        stage('Configure Kubernetes with Ansible') {
            when {
                expression {
                    params.ACTION == 'APPLY'
                }
            }

            steps {
                withCredentials([
                    string(
                        credentialsId: 'github-release-token',
                        variable: 'GITHUB_TOKEN'
                    ),
                    sshUserPrivateKey(
                        credentialsId: 'java-microservice-ssh-key',
                        keyFileVariable: 'SSH_KEY_FILE',
                        usernameVariable: 'SSH_USER'
                    )
                ]) {
                    sh '''
                        set -eu
                        set +x

                        WORK_DIR="$(mktemp -d)"
                        trap 'rm -rf "$WORK_DIR"' EXIT

                        echo "===================================="
                        echo "   GETTING TERRAFORM OUTPUTS"
                        echo "===================================="

                        K8S_INSTANCE_ID=$(
                            terraform output -json kubernetes_instance_ids |
                            python3 -c '
import json, sys
print(json.load(sys.stdin)["control-plane"])
'
                        )

                        K8S_PRIVATE_IP=$(
                            terraform output -json kubernetes_private_ips |
                            python3 -c '
import json, sys
print(json.load(sys.stdin)["control-plane"])
'
                        )

                        test -n "$K8S_INSTANCE_ID"
                        test -n "$K8S_PRIVATE_IP"

                        echo "Instance ID: $K8S_INSTANCE_ID"
                        echo "Private IP: $K8S_PRIVATE_IP"
                        echo "SSH User: $SSH_USER"

                        echo "===================================="
                        echo "   CLONING ANSIBLE REPOSITORY"
                        echo "===================================="

                        cat > "$WORK_DIR/git-askpass.sh" <<'ASKPASS'
#!/bin/sh
case "$1" in
    *Username*) printf '%s\\n' 'swapnil641' ;;
    *Password*) printf '%s\\n' "$GITHUB_TOKEN" ;;
esac
ASKPASS

                        chmod 700 "$WORK_DIR/git-askpass.sh"

                        export GIT_ASKPASS="$WORK_DIR/git-askpass.sh"
                        export GIT_TERMINAL_PROMPT=0

                        git clone \
                            --branch main \
                            https://github.com/swapnil641/kubernetes-ansible-configuration.git \
                            "$WORK_DIR/kubernetes-ansible-configuration"

                        unset GIT_ASKPASS
                        unset GIT_TERMINAL_PROMPT

                        ANSIBLE_DIR="$WORK_DIR/kubernetes-ansible-configuration"

                        test -f "$ANSIBLE_DIR/playbooks/configure-kubernetes.yml"
                        test -f "$ANSIBLE_DIR/playbooks/deploy-monitoring.yml"

                        echo "===================================="
                        echo "   GENERATING ANSIBLE INVENTORY"
                        echo "===================================="

                        cat > "$WORK_DIR/inventory.ini" <<EOF
[kubernetes]
control-plane ansible_host=$K8S_PRIVATE_IP ansible_user=$SSH_USER ansible_python_interpreter=/usr/bin/python3 ansible_ssh_private_key_file=$SSH_KEY_FILE ansible_ssh_common_args='-o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=$WORK_DIR/known_hosts'
EOF

                        echo "Ansible inventory generated."
                        echo "Target: $K8S_PRIVATE_IP"

                        echo "===================================="
                        echo "   TESTING SSH CONNECTION"
                        echo "===================================="

                        SSH_CONNECTED=false

                        for attempt in $(seq 1 30); do

                            if ssh \
                                -i "$SSH_KEY_FILE" \
                                -o IdentitiesOnly=yes \
                                -o BatchMode=yes \
                                -o ConnectTimeout=5 \
                                -o StrictHostKeyChecking=accept-new \
                                -o UserKnownHostsFile="$WORK_DIR/known_hosts" \
                                "$SSH_USER@$K8S_PRIVATE_IP" \
                                'hostname'; then

                                SSH_CONNECTED=true
                                break
                            fi

                            echo "SSH not ready. Attempt $attempt/30"
                            sleep 10
                        done

                        if [ "$SSH_CONNECTED" != "true" ]; then
                            echo "ERROR: SSH connection failed."
                            echo "Check the Jenkins SSH credential and EC2 configuration."
                            exit 1
                        fi

                        echo "===================================="
                        echo "   CONFIGURING KUBERNETES"
                        echo "===================================="

                        ANSIBLE_CONFIG="$ANSIBLE_DIR/ansible.cfg" \
                            ansible-playbook \
                            -i "$WORK_DIR/inventory.ini" \
                            "$ANSIBLE_DIR/playbooks/configure-kubernetes.yml"

                        echo "===================================="
                        echo "   DEPLOYING PROMETHEUS AND GRAFANA"
                        echo "===================================="

                        ANSIBLE_CONFIG="$ANSIBLE_DIR/ansible.cfg" \
                            ansible-playbook \
                            -i "$WORK_DIR/inventory.ini" \
                            "$ANSIBLE_DIR/playbooks/deploy-monitoring.yml"

                        echo "===================================="
                        echo "   KUBERNETES AND MONITORING COMPLETE"
                        echo "===================================="
                    '''
                }
            }
        }
    }

    post {
        always {
            archiveArtifacts(
                artifacts: 'tfplan',
                allowEmptyArchive: true
            )
        }
    }
}
