VERSION=1.18.3
OS=linux
ARCH=amd64

cd $HOME
wget https://storage.googleapis.com/golang/go$VERSION.$OS-$ARCH.tar.gz
tar -xvf go$VERSION.$OS-$ARCH.tar.gz
mv go go-$VERSION
sudo mv go-$VERSION /usr/local

echo "set -gx GOPATH $HOME/projects/go" >> ~/.config/fish.local.fish
echo "fish_add_path -g $HOME/projects/go/bin /usr/local/go-$VERSION/bin" >> ~/.config/fish.local.fish
