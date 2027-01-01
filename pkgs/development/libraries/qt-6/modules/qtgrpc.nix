{
  qtModule,
  makeQtToolsHook,
  qtbase,
  qtdeclarative,
  protobuf,
  grpc,
}:

qtModule rec {
  pname = "qtgrpc";

  propagatedBuildInputs = [
    qtbase
    qtdeclarative
  ];
  buildInputs = [
    protobuf
    grpc
  ];

  nativeBuildInputs = [
    protobuf # for protoc executable
  ];
  setupHook = makeQtToolsHook {
    inherit pname;
    cmakeFileNames = [
      "Qt6GrpcTools"
      "Qt6ProtobufTools"
    ];
  };
}
