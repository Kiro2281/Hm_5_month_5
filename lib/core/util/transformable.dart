mixin Transformable<T> {
  T transform();
}

extension TransformableList<T> on List<Transformable<T>> {
  List<T> transform() => map((model) => model.transform()).toList();
}
